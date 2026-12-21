class_name Bot2D
extends Node
## Le bot du jeu 2D : il joue l'histoire sans parcours écrit à la main. À chaque instant, il
## marche (vraies commandes du héros, chemin de [WalkGrid]) vers le déclencheur disponible le
## plus proche, agit, lit les répliques et prend le premier choix. Il réussit quand le drapeau
## but de son parcours (`data/deux_d/bot/<id>.json`) est posé ; il sauvegarde alors, relit la
## sauvegarde depuis le disque et compare lieu et position. `BOT RÉUSSI` / `BOT ÉCHEC` en sortie.
## Un lieu peut demander un passage écrit (`lieux.<id>`, à chaque visite) : `points` (mètres du
## récit, `attendre` secondes, `agir` : un déclencheur comme une cachette), `course` (il court)
## `choix` (les options prises, dans l'ordre ; 0 ensuite), `eviter` (déclencheurs jamais pris) et
## `en_dernier` (pris seulement quand aucun autre n'est disponible), `eviter_tant_que` (un
## déclencheur évité tant que sa condition du récit tient : l'ordre des portes d'un lieu qui sert

## d'elles-mêmes, seulement par un point. `attendus` : conditions du récit vérifiées en plus du but (`drapeau`, `drapeau=valeur` ; un combat
## du récit, joué par l'IA : [EncounterField2D]).

const ROOT: String = "res://data/deux_d/bot/"
const POSITION_TOLERANCE: float = 0.01

var route: Dictionary = {}
var boot: Boot2D
var elapsed: float = 0.0
## Vrai dès la seconde étape d'une chaîne (`hors_chaine` : les `attendus` qui ne valent que depuis un départ de debug).
var chained: bool = false
## Chaîne qui part du prologue : la loyauté et l'armée sont jouées pour de bon, les attendus `hors_tranche` (la fin du chapitre 14) sont donc vérifiés.
var full_chain: bool = false
## Secondes des étapes déjà jouées d'une chaîne.
var total_elapsed: float = 0.0
var scenes_played: Array[String] = []
var places_seen: Array[String] = []
var done: bool = false
## Sauvegardes relues et trouvées identiques pendant le parcours.
var saves_checked: int = 0
var _grid: WalkGrid
var _grid_place: Place2D
var _path: PackedVector2Array = PackedVector2Array()
var _target: int = -1
var _stuck: float = 0.0
## Visite en cours : le lieu, son passage écrit, le point atteint et l'attente restante.
var _visit: Place2D
var _plan: Dictionary = {}
var _point: int = 0
var _wait: float = 0.0
var _choices: Array = []
## Déclencheurs déjà pris pendant cette visite.
var _acted: Dictionary = {}
## Fois où le héros a été vu dans un passage discret.
var times_caught: int = 0
## Gestes faits sur un point du passage écrit (pour le compte rendu d'un échec).
var _gestures: Array[String] = []
var _offer_wait := 0.0
## Gestes du siège de la visite (`armee` du passage) : « unité:place », « couloir:ordre ».
var _army: Array = []
## Destinations de la carte déjà prises (`destinations` du parcours, dans l'ordre).
var _travelled: int = 0


## Un parcours, ou une chaîne : `chaine` liste des parcours joués l'un après l'autre dans la même
## partie (l'état d'un chapitre sert de départ au suivant, sans départ de debug entre deux). La
## chaîne rend son premier parcours, avec la suite dans `reste` ; `histoire.json` joue ainsi toute l'histoire.
static func load_route(id: String) -> Dictionary:
	var data := DataFile.load_dict(ROOT + id + ".json")
	var chain: Array = data.get("chaine", [])
	if chain.is_empty():
		return data
	var first := DataFile.load_dict(ROOT + str(chain[0]) + ".json")
	first["reste"] = chain.slice(1)
	first["delai_chaine_s"] = float(data.get("delai_s", 7200.0))
	return first


func setup(id: String, target: Boot2D) -> void:
	route = load_route(id)
	full_chain = str(route.get("depart", "")) == "prologue" and route.has("reste")
	boot = target
	Saves.saved.connect(_check_save)


func _exit_tree() -> void:
	if Saves.saved.is_connected(_check_save):
		Saves.saved.disconnect(_check_save)


## Reprise à chaque étape clé : après chaque sauvegarde réussie (drapeau d'histoire, voyage,
## trouvaille), la partie est relue du disque comme au prochain lancement et doit être
## identique à l'état en mémoire, avant et après reconstruction de l'état ([SaveCheck]).
func _check_save(status: Error) -> void:
	if done or status != OK:
		return
	var live := Saves.state.to_dict()
	var reread := SaveSystem.new(Saves.slot_path(Saves.slot)).read()
	var diff := SaveCheck.differences(live, reread)
	if diff.is_empty():
		diff = SaveCheck.differences(live, GameState.from_dict(reread).to_dict())
	saves_checked += 1
	if not diff.is_empty():
		_fail("reprise différente après sauvegarde n°%d (%s) : %s" % [saves_checked,
			Saves.state.place, ", ".join(diff)])


func _physics_process(delta: float) -> void:
	if done or boot.place == null or not is_instance_valid(boot.place) or boot.traveling:
		return
	elapsed += delta
	var place := boot.place
	if _visit != place:
		_start_visit(place)
	# Un combat du récit se joue seul (l'IA joue l'équipe) : le bot attend sa fin.
	var field := place.get_node_or_null("Rencontres") as EncounterField2D
	if field != null:
		field.autoplay = true
		field.bot_defense = "parade"
		if field.busy:
			return
	if Saves.state.flags.get(str(route.get("but", "")), false) and not place.story.is_playing():
		_succeed()
		return
	if elapsed > float(route.get("delai_s", 120.0)):
		_fail("délai dépassé à %s, point %d, vu %d fois, position %s, offert %s, voile %s, gestes %s ; scènes : %s" % [
			place.layout.id, _point, times_caught, place.hero.meters(), place.story.offered_id(), _veil_report(place),
			", ".join(_gestures), ", ".join(scenes_played)])
		return
	var story := place.story
	# Le foyer (SE REPOSER) : l'écran du camp se ferme (PARTIR), la scène reprend.
	var camp := place.get_node_or_null("Foyer") as CampLayer2D
	if camp != null and camp.screen != null:
		camp.screen.closed.emit("")
		return
	var army := place.army
	if army != null and army.is_open():
		for command in _army:
			army.drive(str(command))
		_army.clear()
		army.confirm()
	# La carte du camp (chapitre 12) : le bot choisit la prochaine destination de son parcours.
	if place.journey != null and place.journey.is_open():
		var destinations: Array = route.get("destinations", [])
		var wanted := str(destinations[_travelled]) if _travelled < destinations.size() else ""
		_travelled += 1
		if wanted.is_empty() or not place.journey.choose(wanted):
			place.journey.screen.back_requested.emit()
		return
	if story.motion != null:
		story.motion.skip()
		return
	if story.is_playing():
		var id := story.runner.scene.id
		if scenes_played.is_empty() or scenes_played[-1] != id:
			scenes_played.append(id)
		if story.choices.visible:
			var option := int(_choices.pop_front()) if not _choices.is_empty() else 0
			story.choices.tap(option)
			story.choices.tap(option)
		elif story.panel.visible:
			story.panel.tap()
			story.panel.tap()
		_path = PackedVector2Array()
		return
	_walk(place, delta)


func _walk(place: Place2D, delta: float) -> void:
	if _grid_place != place:
		_grid_place = place
		_grid = WalkGrid.build(place.layout, Hero2D.BODY_RADIUS)
		_path = PackedVector2Array()
	var story := place.story
	place.hero.forced_run = bool(_plan.get("course", false))
	var points: Array = _plan.get("points", [])
	if not StoryScene.holds(str(_plan.get("points_si", "")), Saves.state.flags):
		points = []
	# `passages` : plusieurs passages écrits, le premier dont la condition `si` tient (un lieu qui sert
	# de carrefour se traverse autrement d'une visite à l'autre).
	for passage: Dictionary in _plan.get("passages", []):
		if StoryScene.holds(str(passage.get("si", "")), Saves.state.flags):
			points = passage.get("points", [])
			break
	if _point < points.size():
		_follow_point(place, points[_point], delta)
		return
	if story.offered != -1 and _wanted(story.triggers[story.offered]):
		place.hero.forced_input = Vector2.ZERO
		_acted[str(story.triggers[story.offered].get("id", ""))] = true
		story.act()
		_path = PackedVector2Array()
		return
	var target := _nearest_trigger(place)
	if target == -1:
		place.hero.forced_input = Vector2.ZERO
		return
	var spot_m := Vector2(story.triggers[target].position[0], story.triggers[target].position[1])
	var spot := place.layout.to_px(spot_m)
	if target != _target or _path.is_empty():
		_target = target
		_path = _grid.path(place.hero.position, spot)
		_stuck = 0.0
	while _path.size() > 1 and place.hero.position.distance_to(_path[0]) < 14.0:
		_path.remove_at(0)
	if _path.is_empty():
		_fail("aucun chemin vers %s" % story.triggers[target].get("id", "?"))
		return
	var offset := _path[0] - place.hero.position
	if offset.length() < 6.0:
		# Au bout du chemin : se tourner vers le déclencheur pour qu'il soit offert.
		place.hero.forced_input = Vector2.ZERO
		place.hero.set_facing(PlayerMotor.facing_yaw(spot_m - place.hero.meters()))
		_stuck += delta
		if _stuck > 3.0:
			_fail("déclencheur jamais offert : %s" % story.triggers[target].get("id", "?"))
		return
	var dir := offset.normalized()
	place.hero.forced_input = Vector2(dir.x, -dir.y)


## Déclencheur disponible le plus proche (sauf ceux d'arrivée), ou -1. Ceux de `en_dernier`
## ne sont pris que quand plus aucun autre n'est disponible.
func _nearest_trigger(place: Place2D) -> int:
	var story := place.story
	var available: Array[Dictionary] = []
	for trigger in story.triggers:
		available.append(trigger if not trigger.get("arrivee", false) and _wanted(trigger) \
			and story.available(trigger) else {})
	return Bot2D.nearest(available, place.hero.meters(), _plan.get("en_dernier", []))


## Indice du déclencheur le plus proche de `at` parmi `triggers` (vide = indisponible), ou -1 ;
## ceux de `last` ne comptent que s'il n'en reste aucun autre.
static func nearest(triggers: Array[Dictionary], at: Vector2, last: Array) -> int:
	for pass_last: bool in [false, true]:
		var best := -1
		var best_d := INF
		for i in triggers.size():
			var trigger := triggers[i]
			if trigger.is_empty() or (str(trigger.get("id", "")) in last) != pass_last:
				continue
			var d := at.distance_to(Vector2(trigger.position[0], trigger.position[1]))
			if d < best_d:
				best_d = d
				best = i
		if best != -1:
			return best
	return -1


func _start_visit(place: Place2D) -> void:
	_visit = place
	_grid_place = null
	if places_seen.is_empty() or places_seen[-1] != place.layout.id:
		places_seen.append(place.layout.id)
	_plan = (route.get("lieux", {}) as Dictionary).get(place.layout.id, {})
	_point = 0
	_wait = 0.0
	_choices = (_plan.get("choix", []) as Array).duplicate()
	_acted = {}
	_army = (_plan.get("armee", []) as Array).duplicate()
	if place.stealth != null:
		place.stealth.caught.connect(func() -> void: times_caught += 1)


## Un point du passage écrit : y marcher (en ligne droite, le passage est dégagé), y agir sur
## son déclencheur s'il en a un, attendre, puis passer au suivant.
func _follow_point(place: Place2D, point: Dictionary, delta: float) -> void:
	var at := place.layout.to_px(Vector2(float(point.position[0]), float(point.position[1])))
	var offset := at - place.hero.position
	if _wait <= 0.0 and offset.length() > 10.0:
		var dir := offset.normalized()
		place.hero.forced_input = Vector2(dir.x, -dir.y)
		return
	place.hero.forced_input = Vector2.ZERO
	if _wait <= 0.0:
		var act := str(point.get("agir", ""))
		if not act.is_empty():
			## Le geste n'est pas encore offert (le bouton arrive une image plus tard) : on attend.
			if place.story.offered == -1 \
					or str(place.story.triggers[place.story.offered].get("id", "")) != act:
				_offer_wait += delta
				if _offer_wait < 3.0:
					return
				_offer_wait = 0.0
				_wait = 0.01
				return
			_gestures.append("%s@%d" % [act, _point])
			place.story.act()
		_offer_wait = 0.0
		_wait = maxf(0.01, float(point.get("attendre", 0.0)))
		return
	_wait -= delta
	if _wait <= 0.0:
		_point += 1


## Un déclencheur que le bot prend de lui-même : ni cachette, ni déjà pris pendant cette visite
## (une réplique qu'on peut redemander ne le retient pas en boucle).
func _wanted(trigger: Dictionary) -> bool:
	var id := str(trigger.get("id", ""))
	var until: Dictionary = _plan.get("eviter_tant_que", {})
	if until.has(id) and StoryScene.holds(str(until[id]), Saves.state.flags):
		return false
	return not _is_hideout(trigger) and not _acted.has(id) and not id in (_plan.get("eviter", []) as Array)


static func _is_hideout(trigger: Dictionary) -> bool:
	return str(trigger.get("id", "")).begins_with("cachette_")


func _succeed() -> void:
	done = true
	boot.place.hero.forced_input = Vector2.ZERO
	if (route.get("reste", []) as Array).is_empty():
		var ending: Array[String] = []
		for key: String in ["fin.issue", "jeu.fin", "ch14.essomba", "ch14.couloir_perdu", "fin.etre_cher"]:
			if Saves.state.flags.has(key):
				ending.append("%s=%s" % [key, Saves.state.flags[key]])
		if not ending.is_empty():
			print("BOT FIN : %s" % ", ".join(ending))
	var missing: Array[String] = []
	for flag: String in route.get("attendus", []):
		# Valeur posée par le départ de debug : dans une chaîne, elle vient du jeu joué, pas du départ.
		if chained and (flag in route.get("hors_chaine", []) or (not full_chain and flag in route.get("hors_tranche", []))):
			continue
		if not StoryScene.holds(flag, Saves.state.flags):
			missing.append(flag)
	if not missing.is_empty():
		_fail("drapeaux attendus absents : %s" % ", ".join(missing))
		return
	var expected := Saves.state.place
	Saves.save_now()
	var at := boot.place.hero.meters()
	var reread := GameState.from_dict(SaveSystem.new(Saves.slot_path(Saves.slot)).read())
	var gap := Vector2(reread.position.x, reread.position.z).distance_to(at)
	if reread.place != expected or gap > POSITION_TOLERANCE:
		_fail("sauvegarde relue différente (%s, écart %.3f m)" % [reread.place, gap])
		return
	var rest: Array = route.get("reste", [])
	if not rest.is_empty():
		_next_route(rest)
		return
	print("BOT RÉUSSI : %s en %.1f s ; %d sauvegardes relues ; vu %d fois ; lieux : %s ; scènes : %s" % [route.get("but", ""),
		elapsed, saves_checked, times_caught, ", ".join(places_seen), ", ".join(scenes_played)])
	get_tree().quit(0)


## Étape suivante d'une chaîne : le parcours change, la partie continue (état, sauvegarde, lieu).
func _next_route(rest: Array) -> void:
	print("BOT ÉTAPE : %s en %.1f s ; reste %d" % [route.get("but", ""), elapsed, rest.size()])
	var next := DataFile.load_dict(ROOT + str(rest[0]) + ".json")
	next["reste"] = rest.slice(1)
	next["delai_chaine_s"] = route.get("delai_chaine_s", 7200.0)
	route = next
	chained = true
	total_elapsed += elapsed
	elapsed = 0.0
	done = false
	_visit = null
	_grid_place = null
	_travelled = 0
	_point = 0
	_wait = 0.0
	_target = -1
	_path = PackedVector2Array()


func _veil_report(place: Place2D) -> String:
	if place.stealth == null:
		return "sans passage discret"
	return "actif %s, offrable %s, restant %.1f" % [place.stealth.is_active(), place.stealth.can_veil(),
		place.stealth.stealth.veil_left]


func _fail(reason: String) -> void:
	done = true
	push_error("BOT ÉCHEC : " + reason)
	print("BOT ÉCHEC : " + reason)
	get_tree().quit(1)
