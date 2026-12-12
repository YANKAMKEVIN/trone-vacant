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
const VEIL: Color = Color(0.02, 0.03, 0.08, 0.45)

var place: Place2D
## L'IA joue l'équipe (bot, tests) : graine fixe, animations rapides, pas de bilan.
var autoplay: bool = false
var busy: bool = false
var battle_scene: BattleScene
var on_defeat: Callable
## Bilan du dernier combat ([method Battle.results]), lu par le récit ([StoryBattle]).
var last_results: Dictionary = {}
var _entries: Array[Dictionary] = []
var _veil: ColorRect
## Les ennemis visibles du lieu (null s'il n'y en a pas).
## En jeu automatique : ce que le bot tente à chaque coup ennemi (comme [member EncounterField.bot_defense]).
var bot_defense: String = ""
var posts: GuardPosts2D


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
	busy = true
	_set_exploring(false)
	var seed_ := 1 + int(EncounterField.bot_defeats.get(String(g["rencontre"]), 0)) if autoplay else randi()
	battle_scene = BattleScene.create(String(g["rencontre"]), seed_, opening,
		autoplay, 4.0 if autoplay else 1.0, place.state.party, _chapter())
	var stage := BattleStage2D.new()
	stage.speed = battle_scene.stage.speed
	stage.reduced_motion = battle_scene.stage.reduced_motion
	battle_scene.stage.free()
	battle_scene.stage = stage
	battle_scene.own_world = true
	if autoplay and not battle_scene.battle.moments.training:
		battle_scene.bot_defense = bot_defense
	battle_scene.battle.locked = Unlocks.locked(place.state.flags)
	battle_scene.battle.technique_mults = ProvinceAllegiance.technique_mults(place.state.flags)
	battle_scene.finished.connect(_on_finished.bind(g), CONNECT_ONE_SHOT)
	add_child(battle_scene)
	# Décor peint fixe : la caméra du combat ne quitte pas son plan.
	battle_scene.director.cam.reduced_motion = true
	for c in battle_scene.battle.side_of(Combatant.ENEMY):
		stage.flare(c.uid)
	engaged.emit(String(g["id"]), opening)


func _on_finished(results: Dictionary, g: Dictionary) -> void:
	var outcome := String(results.get("resultat", ""))
	last_results = results
	battle_scene.queue_free()
	battle_scene = null
	EncounterField.record(place.state.flags, String(g["id"]), results)
	var drill := bool(results.get("entrainement", false))
	if outcome == "defaite" and not drill:
		if autoplay:
			EncounterField.bot_defeats[String(g["rencontre"])] = \
				int(EncounterField.bot_defeats.get(String(g["rencontre"]), 0)) + 1
		resolved.emit(String(g["id"]), outcome)
		on_defeat.call()
		return
	_set_exploring(true)
	Audio.resume_place()
	busy = false
	if outcome == "victoire" or drill:
		var flag := EncounterField.flag_of(String(g["id"]))
		place.state.flags[flag] = true
		place.flag_set.emit(flag)
		posts.remove(String(g["id"]))
	else:
		posts.rest(String(g["id"]))
	resolved.emit(String(g["id"]), outcome)


func _chapter() -> int:
	return int(Chapters.current(place.state.flags).get("numero", 0))


## Kamé, les personnages du lieu et les commandes pendant l'exploration ; effacés au combat,
## et le lieu voilé derrière les corps.
func _set_exploring(on: bool) -> void:
	for child in place.world.get_children():
		(child as CanvasItem).visible = on
	if posts != null:
		posts.show_posts(on)
	if place.stick != null:
		place.stick.get_parent().set("visible", on)
	if on:
		if _veil != null:
			_veil.queue_free()
			_veil = null
		place.refresh_cast()
		return
	_veil = ColorRect.new()
	_veil.name = "Voile"
	_veil.color = VEIL
	_veil.size = place.layout.size + Vector2(256, 256)
	_veil.position = Vector2(-128, -128)
	_veil.z_index = 100
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.add_child(_veil)
