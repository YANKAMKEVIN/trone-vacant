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
	target.line_presented.connect(battle._on_line)
	return battle


## Lance le combat de l'étape [param step] ; sans ce groupe dans le lieu, la scène reprend.
func start(step: Dictionary) -> void:
	# Le combat du lieu : [EncounterField] en 3D, [EncounterField2D] dans le jeu 2D.
	var field: Node = director.host.root().get_node_or_null("Rencontres")
	var group: Dictionary = field.call("group", str(step.get("groupe", ""))) if field != null else {}
	if group.is_empty():
		push_warning("Combat « %s » introuvable dans ce lieu : la scène reprend." % step.get("groupe", ""))
		director.resume.call_deferred()
		return
	_step = step
	var id := str(step.get("groupe", ""))
	# Des gardes en course : le combat s'ouvre quand ils sont arrivés.
	while field.has_method("running") and field.call("running", id):
		await get_tree().process_frame
	field.connect("resolved", _on_resolved, CONNECT_ONE_SHOT)
	# Le combat 2D s'ouvre derrière son rideau : sa scène n'existe qu'à « engaged ».
	field.connect("engaged", func(_id: String, _opening: String) -> void:
		(field.get("battle_scene") as BattleScene).script_pause = _moment, CONNECT_ONE_SHOT)
	field.call("engage", group, "normal")


## Réplique avec « approche » : le groupe nommé vient à sa place de combat pendant qu'on parle.
func _on_line(step: Dictionary) -> void:
	var field: Node = director.host.root().get_node_or_null("Rencontres")
	if step.has("approche") and field != null and field.has_method("approach"):
		field.call("approach", str(step["approche"]))


## Moment écrit : la réplique prévue, le temps de la lire, puis le combat reprend.
func _moment(id: String) -> void:
	var line: Dictionary = (_step.get("moments", {}) as Dictionary).get(id, {})
	if line.is_empty():
		return
	var panel := director.panel
	# Le panneau couvrirait à moitié les plaques de l'équipe (vu le 14/12) : elles s'effacent.
	var hud := (director.host.root().get_node("Rencontres").get("battle_scene") as BattleScene).hud
	hud.show_team(false)
	panel.show_line(director.catalog.display_name(str(line.get("dit", ""))), str(line.get("texte", "")))
	var portrait := panel.get_parent().get_node_or_null("Portrait") as DialoguePortrait
	if portrait != null:
		portrait.present(line)
	await get_tree().create_timer(LINE_SECONDS, false).timeout
	panel.visible = false
	if is_instance_valid(hud):
		hud.show_team(true)


func _on_resolved(_id: String, outcome: String) -> void:
	# Une défaite réelle recharge le point de sauvegarde : ne jamais avancer le récit (mode
	# normal).
	var field: Node = director.host.root().get_node_or_null("Rencontres")
	var last: Dictionary = field.get("last_results") if field != null else {}
	var training := bool(last.get("entrainement", false))
	# Mode histoire : la défaite ne recharge rien, le même combat se relance aussitôt.
	if BattleDifficulty.resumes_after(last):
		start.call_deferred(_step)
		return
	if outcome != "victoire" and not training:
		return
	var spare: Dictionary = _step.get("epargne", {})
	if not spare.is_empty() and field != null \
			and not BattleScript.used_any(last.get("decisions", []), spare.get("sans", [])):
		var changes: Dictionary = spare.get("pose", {})
		for key: String in changes:
			director.host.state.flags[key] = changes[key]
	_step = {}
	director.resume()
