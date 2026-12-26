class_name EncounterField
extends Node3D
## Les ennemis visibles d'un lieu et le combat sur place (`data/battle/placements/<lieu>.json`).
## Chaque groupe monte la garde à l'endroit où il combattra, avec son guet ([EncounterWatch]).
## Quand le guet donne une ouverture, Kamé et ses commandes s'effacent, le combat ([BattleScene])
## se joue dans la lumière du lieu, puis :
## - victoire : drapeau `combat.<id>` (la partie est sauvegardée), le groupe ne revient plus ;
## - fuite : le groupe reste, avec un répit avant de pouvoir repérer Kamé à nouveau ;
## - défaite : retour à la dernière sauvegarde ([member on_defeat]), sauf à l'entraînement ; en
##   mode histoire ([BattleDifficulty]), la main revient sur place comme après une fuite ;
## - toujours : `issue.<id>` (victoire, defaite, fuite) et `tombe.<id>.<combattant>` pour chaque
##   allié tombé au moins une fois (Tidiane protégé ou non, dossier 01), et `rendu.<id>` si un
##   ennemi s'est rendu (les gardes du péage épargnés, dossier 09).
## Un groupe peut porter « si » (condition sur les drapeaux) : il n'est posté que si elle tient ;
## « sur_demande » : il n'est posté que quand une scène le lance ([method group]).
## Les systèmes que l'histoire n'a pas ouverts sont fermés dans le combat ([Unlocks]).

signal engaged(id: String, opening: String)
signal resolved(id: String, outcome: String)

const PATH: String = "res://data/battle/placements/%s.json"
## Dans une région, un ennemi posté ne se dessine plus au-delà : il ne ferait que deux points à l'écran (m) [D].
const REGION_REACH: float = 72.0

var place: Place
## L'IA joue l'équipe (bot, tests) : graine fixe, animations rapides, pas de bilan.
var autoplay: bool = false
## Réaction du bot narratif ; les entraînements gardent leur issue écrite.
var bot_defense: String = ""
## Bot : défaites par rencontre ; après une défaite il réessaie avec un autre tirage (graine 1, 2,
## 3…), comme un joueur qui recommence. Statique : le lieu est rechargé après une défaite.
static var bot_defeats: Dictionary = {}
## Un combat est en cours (le bot attend).
var busy: bool = false
var battle_scene: BattleScene
var on_defeat: Callable
var guards: Array[Dictionary] = []
## Bilan du dernier combat ([method Battle.results]), lu par le récit ([StoryBattle]).
var last_results: Dictionary = {}
var _settings: Dictionary = {}
var _entries: Array[Dictionary] = []


## Ajoute les rencontres du lieu à [param target] (une ligne à la fin de `Place._ready`).
static func attach(target: Place) -> EncounterField:
	var field := EncounterField.new()
	field.name = "Rencontres"
	field.place = target
	target.add_child(field)
	return field


static func flag_of(id: String) -> String:
	return "combat." + id


## Distance (m) au-delà de laquelle un groupe se poste ou s'en va pendant qu'on explore une région [D].
const POST_AWAY: float = 30.0
var _since_story: float = 0.0


func _ready() -> void:
	on_defeat = func() -> void: get_tree().reload_current_scene()
	for path in files(place.layout.id):
		var data := DataFile.load_dict(path)
		var gate := String(data.get("si_drapeau", ""))
		if not gate.is_empty() and not place.state.flags.get(gate, false):
			continue
		if _settings.is_empty():
			_settings = data.get("guet", {})
		for entry: Dictionary in data.get("rencontres", []):
			_entries.append(entry)
			if _wanted(entry):
				guards.append(_post(entry))


## Vrai si le groupe [param entry] doit se tenir là maintenant.
func _wanted(entry: Dictionary) -> bool:
	return not place.state.flags.get(flag_of(String(entry["id"])), false) \
			and not bool(entry.get("sur_demande", false)) \
			and StoryScene.holds(String(entry.get("si", "")), place.state.flags) \
			and at_moment(String(entry.get("moment", "")), place.state.moment)


## Dans une région, on ne quitte pas le lieu quand l'histoire avance : le guet suit le récit, un groupe
## à la fois, et jamais sous les yeux du joueur ([constant POST_AWAY]).
func follow_story(at: Vector2) -> void:
	for entry in _entries:
		var id := String(entry["id"])
		var posted := guards.filter(func(g: Dictionary) -> bool: return String(g["id"]) == id)
		var c: Array = entry["terrain"]["centre"]
		# Même nom, autre place (deux postes d'un groupe) : la fiche qui ne vaut pas ne chasse pas l'autre.
		if not posted.is_empty() and posted[0].get("poste", c) != c:
			continue
		if at.distance_to(Vector2(c[0], c[1])) < POST_AWAY or bool(entry.get("sur_demande", false)):
			continue
		if posted.is_empty() and _wanted(entry):
			guards.append(_post(entry))
			return
		if not posted.is_empty() and not _wanted(entry):
			for figure: Node3D in posted[0]["figures"]:
				figure.queue_free()
			guards.erase(posted[0])
			return


## « postes » d'un groupe : où se tient chaque garde avant le combat ([x, z, regard en degrés]),
## en faction avec l'arme qu'il aura au combat ([SentryPost]).
func _station(figure: Node3D, entry: Dictionary, profile: String, index: int) -> void:
	var posts: Array = entry.get("postes", [])
	if index >= posts.size():
		return
	var post: Array = posts[index]
	figure.set_meta("place_combat", figure.position)
	figure.position = Vector3(float(post[0]), place.layout.ground_y(float(post[0]), float(post[1])),
		float(post[1]))
	figure.rotation.y = deg_to_rad(float(post[2]))
	SentryPost.stand(figure, str(ArmamentMesh.data().porteurs.get(profile, "")), index)


## Les gardes postés du groupe [param id] courent à leurs places de combat.
func approach(id: String) -> void:
	for g in guards:
		if String(g.get("id", "")) != id:
			continue
		var yaw: float = (g["origin"] as Transform3D).basis.get_euler().y + PI / 2.0
		for figure: Node3D in g["figures"]:
			if figure.has_meta("place_combat"):
				SentryPost.run(figure, figure.get_meta("place_combat"), yaw, float(g["course"]))


## Vrai tant qu'un garde du groupe [param id] court encore.
func running(id: String) -> bool:
	return guards.any(func(g: Dictionary) -> bool:
		return String(g.get("id", "")) == id and (g["figures"] as Array).any(SentryPost.running))


## Vrai si le moment [param now] convient à la condition [param wanted] d'un groupe : vide
## (toujours), « nuit », ou « !nuit » (tout sauf la nuit). Les bergeries du chapitre 10 : les
## lycaons de nuit sous la Nuit glacée, ou de jour après « Attendre » au foyer (dossier 10).
static func at_moment(wanted: String, now: String) -> bool:
	if wanted.is_empty():
		return true
	if wanted.begins_with("!"):
		return now != wanted.substr(1)
	return now == wanted


## Fichiers des ennemis du lieu [param id] : `<lieu>.json`, puis chaque part d'un chapitre
## `<lieu>.<part>.json` par ordre de nom (deux chapitres dans le même lieu sans se disputer un fichier).
static func files(id: String) -> Array[String]:
	var out: Array[String] = []
	if FileAccess.file_exists(PATH % id):
		out.append(PATH % id)
	var parts: Array[String] = []
	for file in DirAccess.get_files_at(PATH.get_base_dir()):
		if file != id + ".json" and file.begins_with(id + ".") and file.ends_with(".json"):
			parts.append(PATH.get_base_dir() + "/" + file)
	parts.sort()
	out.append_array(parts)
	return out


## Le groupe [param id] (posté s'il ne l'est pas encore et pas encore battu), ou {}.
func group(id: String) -> Dictionary:
	for g in guards:
		if String(g.get("id", "")) == id:
			return g
	if place.state.flags.get(flag_of(id), false):
		return {}
	var known := _entries.filter(func(entry: Dictionary) -> bool:
		return String(entry["id"]) == id and at_moment(String(entry.get("moment", "")), place.state.moment))
	if known.is_empty():
		return {}
	# Un même groupe peut attendre à deux endroits d'une région : le récit dit lequel (`si`).
	var fitting := known.filter(func(entry: Dictionary) -> bool:
		return StoryScene.holds(String(entry.get("si", "")), place.state.flags))
	var g := _post(known[0] if fitting.is_empty() else fitting[0])
	guards.append(g)
	return g


func _post(entry: Dictionary) -> Dictionary:
	var terrain: Dictionary = entry.get("terrain", {})
	var centre: Array = terrain.get("centre", [0.0, 0.0])
	var origin := Transform3D(Basis(Vector3.UP, deg_to_rad(float(terrain.get("yaw_deg", 0.0)))),
		Vector3(float(centre[0]), place.layout.ground_y(float(centre[0]), float(centre[1])),
			float(centre[1])))
	var preview := Battle.create(BattleCatalog.shared(), String(entry["rencontre"]), 1)
	var spots := BattleStage.layout(preview)
	var regard := deg_to_rad(float(entry.get("regard_deg", 0.0)))
	var figures: Array[Node3D] = []
	var middle := Vector2.ZERO
	for c in preview.side_of(Combatant.ENEMY):
		var figure := BattleStage.make_figure(c, preview.catalog.fighters.get(c.base_id, {}))
		figure.name = "Garde_" + c.uid.replace("#", "_")
		figure.position = origin * (spots[c.uid] as Vector3)
		figure.rotation.y = regard
		_station(figure, entry, c.base_id, figures.size())
		add_child(figure)
		if place.layout.region != null:
			for mesh: GeometryInstance3D in figure.find_children("*", "GeometryInstance3D", true, false):
				mesh.visibility_range_end = REGION_REACH
		figures.append(figure)
		middle += Vector2(figure.position.x, figure.position.z)
	middle /= maxf(1.0, figures.size())
	return {"id": String(entry["id"]), "rencontre": String(entry["rencontre"]), "origin": origin, "poste": centre,
		"camera": terrain.get("camera", {}),
		"figures": figures, "watch": EncounterWatch.create(middle, regard, _settings), "repit": 0.0,
		"portee": float(_settings.get("portee", 6.0)), "course": float(entry.get("course_m_s", 4.5))}


func _physics_process(delta: float) -> void:
	# Kamé figé (voile des shaders, plan d'arrivée) : engagé là, le combat se faisait voler sa
	# caméra à la fin de l'attente et se jouait vu de l'exploration.
	if busy or place.player == null or not place.player.is_physics_processing() \
			or (place.shots != null and place.shots.playing):
		return
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	_since_story += delta
	if _since_story > 0.7 and place.layout.region != null:
		_since_story = 0.0
		follow_story(at)
	for g in guards:
		var watch: EncounterWatch = g["watch"]
		if float(g["repit"]) > 0.0:
			g["repit"] = float(g["repit"]) - delta
			watch.time += delta
			continue
		# Le milieu et la météo règlent la portée du regard (brume, herbes hautes, gorge).
		watch.sight_range = place.watch_range(float(g["portee"]))
		var opening := watch.step(delta, at, place.player.facing)
		if not opening.is_empty():
			engage(g, opening)
			return


## Lance le combat du groupe [param g] avec [param opening] (avantage, normal, embuscade).
func engage(g: Dictionary, opening: String) -> void:
	busy = true
	_set_exploring(false)
	for figure: Node3D in g["figures"]:
		figure.visible = false
	var seed_ := 1 + int(bot_defeats.get(String(g["rencontre"]), 0)) if autoplay else randi()
	battle_scene = BattleScene.create(String(g["rencontre"]), seed_, opening,
		autoplay, 4.0 if autoplay else 1.0, place.state.party, chapter())
	if autoplay and not battle_scene.battle.moments.training:
		battle_scene.bot_defense = bot_defense
	battle_scene.own_world = false
	battle_scene.teach = true
	battle_scene.teach_flags = place.state.flags
	battle_scene.battle.momentum.configure(place.state.flags)
	battle_scene.battle.locked = Unlocks.locked(place.state.flags)
	# Faiblesses déjà révélées (bestiaire de la partie) : connues dès le début du combat.
	battle_scene.battle.bestiary = place.state.bestiary.weaknesses()
	battle_scene.battle.technique_mults = ProvinceAllegiance.technique_mults(place.state.flags)
	battle_scene.stage.transform = g["origin"]
	battle_scene.stage.camera_override = g["camera"]
	battle_scene.finished.connect(_on_finished.bind(g), CONNECT_ONE_SHOT)
	add_child(battle_scene)
	var entry: Dictionary = BattleSettings.presentation().get("entree", {})
	for c in battle_scene.battle.side_of(Combatant.ENEMY):
		battle_scene.stage.flare(c.uid)
	battle_scene.stage.slow_motion(float(entry.get("ralenti", 1.0)), float(entry.get("duree", 0.0)))
	engaged.emit(String(g["id"]), opening)


func _on_finished(results: Dictionary, g: Dictionary) -> void:
	var outcome := String(results.get("resultat", ""))
	last_results = results
	place.state.bestiary.record_battle(results)
	battle_scene.queue_free()
	battle_scene = null
	record(place.state.flags, String(g["id"]), results)
	var drill := bool(results.get("entrainement", false))
	if outcome == "defaite" and not drill:
		if autoplay:
			bot_defeats[String(g["rencontre"])] = int(bot_defeats.get(String(g["rencontre"]), 0)) + 1
		# Mode histoire : pas de retour à la sauvegarde, la main revient sur place (comme une
		# fuite) et un combat du récit se relance ([StoryBattle]).
		if not BattleDifficulty.resumes_after(results):
			resolved.emit(String(g["id"]), outcome)
			on_defeat.call()
			return
	if outcome == "victoire" or drill:
		for figure: Node3D in g["figures"]:
			figure.queue_free()
		guards.erase(g)
	else:
		for figure: Node3D in g["figures"]:
			figure.visible = true
		g["repit"] = float(_settings.get("repit", 4.0))
	_set_exploring(true)
	Audio.resume_place()
	busy = false
	if outcome == "victoire" or drill:
		var flag := flag_of(String(g["id"]))
		place.state.flags[flag] = true
		place.flag_set.emit(flag)
	resolved.emit(String(g["id"]), outcome)


## Chapitre de l'histoire en cours (« numero » de `chapitres.json`, pour le rattrapage
## d'expérience), sinon celui du lieu.
func chapter() -> int:
	var number := int(Chapters.current(place.state.flags).get("numero", -1))
	if number >= 0:
		return number
	return int((place.layout.data.get("climat", {}) as Dictionary).get("chapitre", 0))


## Drapeaux du bilan : issue du combat, alliés tombés, ennemis rendus (lus par les scènes).
static func record(flags: Dictionary, id: String, results: Dictionary) -> void:
	flags["issue." + id] = String(results.get("resultat", ""))
	for who: String in results.get("tombes", []):
		flags["tombe.%s.%s" % [id, who]] = true
	if not (results.get("rendus", []) as Array).is_empty():
		flags["rendu." + id] = true


## Kamé, sa caméra et ses commandes pendant l'exploration ; effacés pendant le combat.
func _set_exploring(on: bool) -> void:
	var player := place.player
	player.visible = on
	player.velocity = Vector3.ZERO
	player.set_physics_process(on)
	_rest_doubles(not on)
	_set_story_texts(on)
	_set_combat_fog(on)
	if place.stick != null and place.stick.get_parent() is CanvasLayer:
		(place.stick.get_parent() as CanvasLayer).visible = on
	if on and place.camera_rig != null and place.camera_rig.camera != null:
		place.camera_rig.camera.current = true


## Le Kamé et l'équipe de l'exploration, cachés par ceux du combat : leurs squelettes ne s'animent plus.
func _rest_doubles(resting: bool) -> void:
	var bodies: Array[Node] = [place.player.model]
	if place.followers != null:
		for f: Dictionary in place.followers.followers:
			bodies.append(f.body)
	for body in bodies:
		if body != null and is_instance_valid(body):
			body.process_mode = Node.PROCESS_MODE_DISABLED if resting else Node.PROCESS_MODE_INHERIT


## Les textes de l'exploration (réplique en marchant, objectif, nom du lieu, bouton) quittent
## l'écran pendant le combat, comme en 2D (QA 3D : ils restaient collés sur le combat).
func _set_story_texts(on: bool) -> void:
	var story := place.story
	if story == null or story.banner == null:
		return
	story.banner.set_fighting(not on)
	if not on:
		story.subtitle.hide_now()
		story.title.hide_now()
		story.button.offer("")


## Part du brouillard gardée pendant un combat sur place [D] : dans les Lacs de Brume, la brume
## effaçait l'équipe et les ennemis (QA 3D, chapitre 3).
const COMBAT_FOG_SHARE: float = 0.4


## Allège le brouillard du lieu pour la durée du combat, puis le rend tel qu'il était.
func _set_combat_fog(exploring: bool) -> void:
	for node: Node in place.find_children("*", "WorldEnvironment", true, false):
		var environment := (node as WorldEnvironment).environment
		if environment == null:
			continue
		if not exploring and not environment.has_meta("fog_avant_combat"):
			environment.set_meta("fog_avant_combat", environment.fog_density)
			environment.fog_density *= COMBAT_FOG_SHARE
		elif exploring and environment.has_meta("fog_avant_combat"):
			environment.fog_density = float(environment.get_meta("fog_avant_combat"))
			environment.remove_meta("fog_avant_combat")

