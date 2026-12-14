class_name HoldCounter
extends Label
## Combat à tenir (`tenir` d'une rencontre : l'épreuve de la brume) : ce qu'on attend et les
## tours qui restent, sous la file des tours, en OR (« JUSQU'À L'AUBE · 3 / 10 ») ; combat « Fuir »
## ([BattleObjective]) : les cases faites vers la sortie (« REJOINDRE LES PIROGUES · 1 / 3 »).

var _battle: Battle
## Les consignes de la défense ([DefenseWindow]) occupent la même place : le compteur s'efface tant
## qu'elles sont à l'écran (combat du léopard : deux textes l'un sur l'autre).
var cues: CanvasItem


static func attach(hud: Control, battle: Battle) -> HoldCounter:
	if battle.moments.hold_turns <= 0 and not battle.objective.is_escape():
		return null
	var counter := HoldCounter.new()
	counter.name = "ATenir"
	counter._battle = battle
	UiStyle.style_label(counter, "bouton")
	counter.add_theme_color_override("font_color", UiTokens.color("OR"))
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(counter)
	counter.refresh()
	return counter


## Texte du compteur pour le tour [param turn] sur [param total].
static func text_for(label: String, turn: int, total: int) -> String:
	var head := label.to_upper() if not label.is_empty() else I18n.t("TENIR")
	return "%s · %d / %d" % [head, mini(turn, total), total]


func _process(_delta: float) -> void:
	modulate.a = 0.0 if cues != null and cues.visible else 1.0


func refresh() -> void:
	var goal := _battle.objective
	if goal.is_escape():
		text = text_for(goal.label, goal.progress, goal.cases)
		return
	text = text_for(_battle.moments.hold_label, _battle.turn_count, _battle.moments.hold_turns)


func place_at(width: float, top: float) -> void:
	size = Vector2(width, 48)
	position = Vector2(0, top)
