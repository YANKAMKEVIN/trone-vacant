class_name CombatPrimer
extends Control
## Le premier combat de la partie : une carte qui dit comment on se bat (attaque au bon moment,
## parade, saut), fermée par COMPRIS. Voir docs/tech/combat_actif.md.

signal closed


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var veil := ColorRect.new()
	veil.color = Color(0.0, 0.0, 0.0, 0.62)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", CombatUi.panel(true))
	# Centrée par un conteneur : placée vide, la carte grandissait vers le bas, hors de l'écran (QA 2D).
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(minf(UiTokens.size("cible_min") * 11.0, 900.0), 0.0)
	box.add_theme_constant_override("separation", int(UiTokens.size("espacement")) * 2)
	panel.add_child(box)
	var title := UiStyle.label(I18n.t("COMMENT SE BATTRE"), "bouton")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	for line: String in [
		I18n.t("ATTAQUER : choisis une action puis une cible. Un cercle d'or se resserre : touche l'écran quand il rejoint le cercle turquoise."),
		I18n.t("Pile au bon moment, c'est PARFAIT : 25 % de dégâts en plus. Trop tôt ou trop tard, les dégâts restent normaux, sans bonus."),
		I18n.t("SE DÉFENDRE : quand un ennemi lève son arme, un cercle d'or se resserre sur toi. Touche PARADE (ou n'importe où) quand il se pose sur l'anneau turquoise. À SAUTEZ !, touche SAUTER : les coups au sol ne se parent pas."),
	]:
		var text := UiStyle.label(line, "texte")
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		CombatUi.readable(text)
		box.add_child(text)
	var ok := CombatUi.button(I18n.t("COMPRIS"))
	ok.pressed.connect(close)
	box.add_child(ok)
	_focus.call_deferred(ok)


func _focus(button: Button) -> void:
	if is_instance_valid(button) and button.is_visible_in_tree() and button.focus_mode != Control.FOCUS_NONE:
		button.grab_focus()


func close() -> void:
	closed.emit()
	queue_free()
