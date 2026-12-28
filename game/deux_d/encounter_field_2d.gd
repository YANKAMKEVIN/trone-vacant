class_name EncounterField2D
extends Node
## Les combats d'un lieu du jeu 2D (`data/battle/placements/<lieu>.json`, les mêmes que le 3D),
## lancés par le récit ([StoryBattle], groupe « sur demande » ou posté). Le combat ([BattleScene])
## se joue sur [BattleStage2D] devant le lieu peint assombri ; Kamé, les personnages du lieu et
## ses commandes s'effacent le temps du combat. Bilan comme [EncounterField] :
## - victoire : drapeau `combat.<id>` ; défaite : retour à la dernière sauvegarde, sauf à
##   l'entraînement ; toujours `issue.<id>`, `tombe.<id>.<combattant>`, `rendu.<id>`.
## Les groupes postés montent la garde en exploration ([GuardPosts2D], le guet du jeu 3D) : le
## guet donne l'ouverture (avantage, normal, embuscade) et lance le combat ; une fuite leur laisse
## un répit, une victoire les retire.

signal engaged(id: String, opening: String)
signal resolved(id: String, outcome: String)

## Voile posé sur le lieu pendant le combat (le décor s'efface derrière les corps) [D].
const VEIL: Color = Color(0.02, 0.03, 0.08, 0.3)
## Part du voile que prennent aussi les corps [D] : ils restent plus clairs que le décor (lisibles)
## sans briller par-dessus, comme s'ils étaient sous la même lumière.
const BODY_VEIL: float = 0.45

var place: Place2D
## L'IA joue l'équipe (bot, tests) : graine fixe, animations rapides, pas de bilan.
var autoplay: bool = false
## Rencontres demandées mais absentes des données (message affiché, rien joué).
var unknown_skipped: int = 0
var busy: bool = false
var battle_scene: BattleScene
var on_defeat: Callable
## Bilan du dernier combat ([method Battle.results]), lu par le récit ([StoryBattle]).
var last_results: Dictionary = {}
var _entries: Array[Dictionary] = []
var _veil: Control
## Les ennemis visibles du lieu (null s'il n'y en a pas).
## En jeu automatique : ce que le bot tente à chaque coup ennemi (comme [member EncounterField.bot_defense]).
var bot_defense: String = ""
var posts: GuardPosts2D
## Le rideau d'encre passe avant et après le combat (pas sans écran : tests et bot de la CI).
var with_curtain: bool = DisplayServer.get_name() != "headless"
var curtain: Curtain2D


## Ajoute les combats du lieu à [param target] (nœud « Rencontres », que le récit cherche).
static func attach(target: Place2D) -> EncounterField2D:
	var field := EncounterField2D.new()
	field.name = "Rencontres"
	field.place = target
	target.add_child(field)
	return field


func _ready() -> void:
	on_defeat = func() -> void: get_tree().reload_current_scene()
	for path in EncounterField.files(place.layout.id):
		var data := DataFile.load_dict(path)
		var gate := String(data.get("si_drapeau", ""))
		if not gate.is_empty() and not place.state.flags.get(gate, false):
			continue
		if posts == null and data.has("guet"):
			posts = GuardPosts2D.create(place, data.get("guet", {}))
		for entry: Dictionary in data.get("rencontres", []):
			preload("res://core/battle/encounter_legacy_victory.gd").restore(place.state,entry)
			if StoryScene.holds(String(entry.get("si", "")), place.state.flags):
				_entries.append(entry)
	if posts == null:
		posts = GuardPosts2D.create(place, {})
	posts.field = self
	place.add_child.call_deferred(posts)
	posts.spotted.connect(func(id: String, opening: String) -> void: engage(posts.find(id), opening))
	for entry in _entries:
		if not bool(entry.get("sur_demande", false)) and not group(String(entry["id"])).is_empty():
			posts.post(entry)
	BattleLoader2D.attach(self, _pending())


## Lieu quitté avant que les postes n'y soient ajoutés (retour rapide à l'écran titre) : ils
## partent avec lui au lieu de rester orphelins.
func _exit_tree() -> void:
	if posts != null and is_instance_valid(posts) and posts.get_parent() == null:
		posts.queue_free()


## Le groupe [param id] s'il n'est pas encore battu, sinon {}.
func group(id: String) -> Dictionary:
	if place.state.flags.get(EncounterField.flag_of(id), false):
		return {}
	for entry in _entries:
		if String(entry["id"]) == id \
				and EncounterField.at_moment(String(entry.get("moment", "")), place.state.moment):
			return {"id": id, "rencontre": String(entry["rencontre"])}
	return {}


## Lance le combat du groupe [param g] avec [param opening] (avantage, normal, embuscade).
func engage(g: Dictionary, opening: String) -> void:
	if busy:
		return
	# Rencontre absente des données : message clair, l'exploration continue (jamais un combat vide).
	if not BattleCatalog.shared().encounters.has(String(g.get("rencontre", ""))):
		push_warning("Rencontre inconnue : %s" % g.get("rencontre", ""))
		place.story.banner.notify(I18n.t("Ce combat est introuvable dans cette version."), "perte")
		unknown_skipped += 1
		return
	busy = true
	if with_curtain:
		place.hero.velocity = Vector2.ZERO
		place.hero.set_physics_process(false)
		if place.stick != null:
			place.stick.set_enabled(false)
		# Les gardes qui l'ont vue le montrent un instant avant que le rideau ne tombe.
		var alerted: bool = posts != null and not posts.find(String(g.get("id", ""))).is_empty()
		if alerted:
			await posts.alert(String(g["id"]))
		curtain = Curtain2D.create(self)
		await curtain.cover()
		if alerted:
			posts.clear_alert(String(g["id"]))
	_begin(g, opening)
	if with_curtain:
		curtain.leave()


## Rencontres du lieu encore à jouer.
func _pending() -> Array[String]:
	var out: Array[String] = []
	for entry in _entries:
		if not group(String(entry["id"])).is_empty():
			out.append(String(entry["rencontre"]))
	return out


func _begin(g: Dictionary, opening: String) -> void:
	_set_exploring(false)
	var seed_ := 1 + int(EncounterField.bot_defeats.get(String(g["rencontre"]), 0)) if autoplay else randi()
	battle_scene = BattleScene.create(String(g["rencontre"]), seed_, opening,
		autoplay, 4.0 if autoplay else 1.0, place.state.party, _chapter())
	var stage := BattleStage2D.new()
	stage.light = body_light()
	stage.cast_shadow = place.layout.data.get("ombre_combat", BattleStage2D.CAST_SHADOW)
	stage.frame_for(backdrop())
	stage.scene_mean = _combat_mean()
	stage.speed = battle_scene.stage.speed
	stage.reduced_motion = battle_scene.stage.reduced_motion
	battle_scene.stage.free()
	battle_scene.stage = stage
	battle_scene.own_world = true
	if autoplay and not battle_scene.battle.moments.training:
		battle_scene.bot_defense = bot_defense
	battle_scene.battle.locked = Unlocks.locked(place.state.flags)
	# Faiblesses déjà révélées (bestiaire de la partie) : connues dès le début du combat.
	battle_scene.battle.bestiary = place.state.bestiary.weaknesses()
	battle_scene.battle.technique_mults = ProvinceAllegiance.technique_mults(place.state.flags)
	battle_scene.teach = true
	battle_scene.teach_flags = place.state.flags
	battle_scene.finished.connect(_on_finished.bind(g), CONNECT_ONE_SHOT)
	add_child(battle_scene)
	# Décor peint fixe : la caméra du combat ne quitte pas son plan.
	battle_scene.director.cam.reduced_motion = true
	for c in battle_scene.battle.side_of(Combatant.ENEMY):
		stage.flare(c.uid)
	engaged.emit(String(g["id"]), opening)


## Lumière des corps en combat : la teinte du lieu (moment, éclairage du récit) sous une part du voile.
func body_light() -> Color:
	var tint := Color.WHITE
	var lit := place.get_node_or_null("Eclairage") as CanvasModulate
	if lit != null:
		tint = lit.color * PlaceLight2D.body_balance(lit.color)
	var painted := str(backdrop().get("image", ""))
	if ResourceLoader.exists(painted):
		# Fond peint à hauteur des corps, sans voile : ils prennent sa lumière.
		tint *= ambient({"couches": [{"image": painted}]})
		tint.a = 1.0
		return tint
	tint *= ambient(place.layout.data)
	var veiled := tint.lerp(Color(VEIL.r, VEIL.g, VEIL.b), VEIL.a * BODY_VEIL)
	veiled.a = 1.0
	return veiled


## Lumière ambiante d'une peinture : sa couleur moyenne, ramenée à une teinte (la plus forte
## composante à 1) et à une clarté [D] ; une nuit bleue bleuit et assombrit les corps, une cour au
## soleil les réchauffe.
static func ambient(map: Dictionary) -> Color:
	var layers: Array = map.get("couches", [])
	if layers.is_empty() or not ResourceLoader.exists(str(layers[0].get("image", ""))):
		return Color.WHITE
	var img := (load(str(layers[0].image)) as Texture2D).get_image()
	if img == null:
		return Color.WHITE
	img = img.duplicate() as Image
	if img.is_compressed():
		img.decompress()
	img.resize(1, 1, Image.INTERPOLATE_BILINEAR)
	var c := img.get_pixel(0, 0)
	var top := maxf(maxf(c.r, c.g), maxf(c.b, 0.01))
	var tone := Color(c.r / top, c.g / top, c.b / top)
	var bright := clampf(0.3 + c.get_luminance() * 1.3, 0.55, 1.0)
	var out := Color.WHITE.lerp(tone, 0.55) * bright
	out.a = 1.0
	return out


func _on_finished(results: Dictionary, g: Dictionary) -> void:
	var outcome := String(results.get("resultat", ""))
	last_results = results
	place.state.bestiary.record_battle(results)
	battle_scene.queue_free()
	battle_scene = null
	EncounterField.record(place.state.flags, String(g["id"]), results)
	var drill := bool(results.get("entrainement", false))
	if outcome == "defaite" and not drill:
		if autoplay:
			EncounterField.bot_defeats[String(g["rencontre"])] = \
				int(EncounterField.bot_defeats.get(String(g["rencontre"]), 0)) + 1
		# Mode histoire ([BattleDifficulty]) : la main revient sur place, comme après une fuite.
		if not BattleDifficulty.resumes_after(results):
			resolved.emit(String(g["id"]), outcome)
			on_defeat.call()
			return
	_set_exploring(true)
	if with_curtain:
		Curtain2D.create(self).leave()
	Audio.resume_place()
	busy = false
	if outcome == "victoire" or drill:
		var flag := EncounterField.flag_of(String(g["id"]))
		place.state.flags[flag] = true
		place.flag_set.emit(flag)
		posts.remove(String(g["id"]), with_curtain)
	else:
		posts.rest(String(g["id"]))
	resolved.emit(String(g["id"]), outcome)


func _chapter() -> int:
	return int(Chapters.current(place.state.flags).get("numero", 0))


## Kamé, les personnages du lieu et les commandes pendant l'exploration ; effacés au combat,
## et le lieu voilé derrière les corps.
var _forced_before: Vector2 = Vector2.INF


func _set_exploring(on: bool) -> void:
	for child in place.world.get_children():
		(child as CanvasItem).visible = on
	if posts != null:
		posts.show_posts(on)
	if place.stick != null:
		place.stick.get_parent().set("visible", on)
		# Pouce gardé sur le joystick au départ du combat : sans cela le héros caché continue de
		# marcher et la caméra emporte le fond de combat (retour du contrôle du 14/12).
		place.stick.set_enabled(on)
	if on:
		place.hero.forced_input = _forced_before
	else:
		_forced_before = place.hero.forced_input
		place.hero.forced_input = Vector2.ZERO
	_set_story(on)
	place.hero.velocity = Vector2.ZERO
	place.hero.set_physics_process(on)
	place.set_process(on)
	if on:
		if _veil != null:
			_veil.queue_free()
			_veil = null
		place.refresh_cast()
		return
	var painted := str(backdrop().get("image", ""))
	if ResourceLoader.exists(painted):
		_veil = _backdrop_rect(load(painted) as Texture2D)
	else:
		_veil = ColorRect.new()
		_veil.name = "Voile"
		(_veil as ColorRect).color = VEIL
		_veil.size = place.layout.size + Vector2(256, 256)
		_veil.position = Vector2(-128, -128)
	_veil.z_index = 100
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.add_child(_veil)
	if _veil is TextureRect:
		var tint := place.get_node_or_null("Eclairage") as CanvasModulate
		Ambience2D.attach_backdrop(_veil as TextureRect, place.layout.id, tint.color if tint != null else Color.WHITE)
		Weather2D.attach_backdrop(_veil, place.layout.id, place.state)


## Les textes de l'exploration (réplique en marchant, objectif, nom du lieu, bouton) quittent
## l'écran pendant le combat ; les déclencheurs du récit attendent.
func _set_story(on: bool) -> void:
	var story := place.story
	if story == null or story.banner == null:
		return
	story.set_physics_process(on)
	story.banner.set_fighting(not on)
	if not on:
		story.subtitle.hide_now()
		story.title.hide_now()
		story.button.offer("")


## Fond de combat peint du lieu (`fond_combat` de la carte : image, plan de caméra), vide sinon.
func backdrop() -> Dictionary:
	return place.layout.data.get("fond_combat", {})


## Le fond peint couvre tout l'écran vu par la caméra du lieu (comme un « cover » : sans bande).
func _backdrop_rect(texture: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = "FondCombat"
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var view := place.get_viewport_rect().size
	var cam := place.camera
	var zoom := cam.zoom if cam != null else Vector2.ONE
	var center := cam.get_screen_center_position() if cam != null else view / 2.0
	rect.size = view / zoom
	rect.position = center - rect.size / 2.0
	return rect


## Luminosité moyenne attendue du fond de combat (peinture × lumière du moment), pour sa relève.
func _combat_mean() -> float:
	var mean := Exposure2D.painted_mean(place.layout.id, "combats")
	if mean < 0.0:
		return place.scene_mean()
	var lit := place.get_node_or_null("Eclairage") as CanvasModulate
	return mean * Exposure2D.tint_gain(lit.color) if lit != null else mean
