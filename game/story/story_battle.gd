class_name StoryBattle
extends Node
## Le combat d'une scène (étape `{"evenement": "combat", "groupe": "<id>", "moments": {…}}`) :
## lance sur place le groupe d'ennemis du lieu (`data/battle/placements/<lieu>.json`, joué par
## [EncounterField]) et reprend la scène à la fin du combat. Un moment écrit du combat (par
## exemple l'étincelle d'Alma) peut porter une réplique : `"moments": {"<id>": {"dit", "texte"}}`,
## affichée [member LINE_SECONDS] secondes pendant que le combat attend.
## `"epargne": {"sans": ["frapper_lance", …], "pose": {…}}` pose ces drapeaux si l'équipe n'a
## jamais lancé ces techniques (tenir le léopard sans le blesser : trace « miséricorde »).

const LINE_SECONDS: float = 1.8

var director: StoryDirector
var _step: Dictionary = {}


static func attach(target: StoryDirector) -> StoryBattle:
	var battle := StoryBattle.new()
	battle.name = "Combat"
	battle.director = target
	target.add_child(battle)
	return battle


## Lance le combat de l'étape [param step] ; sans ce groupe dans le lieu, la scène reprend.
func start(step: Dictionary) -> void:
	var field := director.host.root().get_node_or_null("Rencontres") as EncounterField
	var group := field.group(str(step.get("groupe", ""))) if field != null else {}
	if group.is_empty():
		push_warning("Combat « %s » introuvable dans ce lieu : la scène reprend." % step.get("groupe", ""))
		director.resume.call_deferred()
		return
	_step = step
	field.resolved.connect(_on_resolved, CONNECT_ONE_SHOT)
	field.engage(group, "normal")
	field.battle_scene.script_pause = _moment


## Moment écrit : la réplique prévue, le temps de la lire, puis le combat reprend.
func _moment(id: String) -> void:
	var line: Dictionary = (_step.get("moments", {}) as Dictionary).get(id, {})
	if line.is_empty():
		return
	var panel := director.panel
	panel.show_line(director.catalog.display_name(str(line.get("dit", ""))), str(line.get("texte", "")))
	await get_tree().create_timer(LINE_SECONDS).timeout
	panel.visible = false


func _on_resolved(_id: String, outcome: String) -> void:
	# Une défaite réelle recharge le point de sauvegarde : ne jamais avancer le récit.
	var training := bool(director.host.root().get_node("Rencontres").last_results.get("entrainement", false))
	if outcome != "victoire" and not training:
		return
	var spare: Dictionary = _step.get("epargne", {})
	var field := director.host.root().get_node_or_null("Rencontres") as EncounterField
	if not spare.is_empty() and field != null \
			and not BattleScript.used_any(field.last_results.get("decisions", []), spare.get("sans", [])):
		var changes: Dictionary = spare.get("pose", {})
		for key: String in changes:
			director.host.state.flags[key] = changes[key]
	_step = {}
	director.resume()
