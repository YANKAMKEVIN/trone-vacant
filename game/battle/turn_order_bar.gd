class_name TurnOrderBar
extends HBoxContainer
## Ordre des tours, en haut au centre (bible UI/UX) : les médaillons des prochains à agir, de
## gauche à droite ; celui qui agit est plus grand et cerclé de TURQUOISE ; les ennemis sont des
## médaillons BRAISE, les alliés LAITON. Le joueur voit tout de suite qui le Ralenti a repoussé.

var _shown: Array[String] = []
var _current: String = "-"


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Montre [param order] (identifiants) ; [param current] est en tête et agrandi.
func show_order(battle: Battle, order: Array[String], current: String) -> void:
	if order == _shown and current == _current:
		return
	_shown = order.duplicate()
	_current = current
	for child in get_children():
		child.queue_free()
	for i in order.size():
		var c := battle.find(order[i])
		add_child(_medallion(c, i == 0 and order[i] == current))
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, UiTokens.duration("micro_max"))
	queue_redraw()


## Palais : un rail de laiton à veines turquoise relie les médaillons (dessiné sous eux).
func _draw() -> void:
	if not UiStyle.palace() or get_child_count() == 0:
		return
	var h := 40.0
	draw_style_box(UiPalace.box("rail"), Rect2(-48, (size.y - h) / 2.0, size.x + 96, h))


## Initiales d'un combattant (« Kamé » → « K », « Garde d'Essomba B » → « GB »).
static func initials(c: Combatant) -> String:
	var words := c.display_name.split(" ", false)
	var out := words[0].left(1)
	if words.size() > 1 and words[-1].length() == 1:
		out += words[-1]
	return out.to_upper()


func _medallion(c: Combatant, acting: bool) -> Control:
	var side := UiTokens.size("combat_medaillon_actif" if acting else "combat_medaillon")
	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(side, side)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", UiStyle.medallion(side,
		"choisi" if acting else ("normal" if c.is_ally() else "ennemi")))
	var l := UiStyle.label(initials(c), "titre", "titre_ecran" if acting else "locuteur")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not c.is_ally():
		l.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
	box.add_child(l)
	box.tooltip_text = c.display_name
	box.set_meta("uid", c.uid)
	if acting and UiStyle.palace():
		_breathe(box, side)
	return box


## L'anneau turquoise de celui qui agit respire doucement (palais).
func _breathe(box: Control, side: float) -> void:
	box.pivot_offset = Vector2(side, side) / 2.0
	var half := UiTokens.duration("pulsation") / 2.0
	var t := box.create_tween().set_loops()
	t.tween_property(box, "scale", Vector2.ONE * 1.06, half).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(box, "self_modulate", Color(1.25, 1.25, 1.25), half)
	t.tween_property(box, "scale", Vector2.ONE, half).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(box, "self_modulate", Color.WHITE, half)
