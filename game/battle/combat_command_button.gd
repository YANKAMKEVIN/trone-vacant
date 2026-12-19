class_name CombatCommandButton
extends Button
## Hiérarchie des commandes : frappe large, secondaires sobres, détail sans déplacement.

signal highlight_changed(active: bool)

var airy: bool = false
var detail: Label
var title: Label
var mark: CommandIcon
var primary: bool = false
var _hovered: bool = false
var _active: bool = false


static func make(label: String, hint: String, id: String, weapon: String, airy_: bool = false) -> CombatCommandButton:
	var b := CombatCommandButton.new()
	b.primary = id == "frapper"
	b.airy = airy_
	var width_token := "combat_commande_largeur" if b.primary else "combat_commande_secondaire"
	if b.airy:
		width_token = "combat_aere_commande_largeur" if b.primary else "combat_aere_commande_secondaire"
	b.custom_minimum_size = Vector2(UiTokens.size(width_token), UiTokens.size("cible_min"))
	b.set_meta("label", label)
	b.set_meta("command", id)
	b.tooltip_text = label + (" — " + hint if not hint.is_empty() else "")
	for state in ["normal", "disabled"]:
		b.add_theme_stylebox_override(state, _box(b.primary, false, b.airy))
	for state in ["hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, _box(b.primary, true, b.airy))
	var focus_box := _box(b.primary, true, b.airy)
	focus_box.draw_center = false
	b.add_theme_stylebox_override("focus", focus_box)
	var row: BoxContainer = HBoxContainer.new() if b.primary or b.airy else VBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := UiTokens.size("espacement") if b.primary else UiTokens.size("marge_interne") * 0.5
	row.offset_left = pad
	row.offset_right = -pad
	row.offset_top = pad * 0.5
	row.offset_bottom = -pad * 0.5
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", int(pad * 0.25))
	b.add_child(row)
	var kind := CommandIcon.weapon_kind(weapon) if b.primary else id
	b.mark = CommandIcon.make(kind, UiTokens.size("combat_commande_primaire_icone")
		if b.primary else UiTokens.size("combat_aere_commande_icone" if b.airy else "combat_commande_icone"), UiTokens.color("LAITON"))
	b.mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b.mark)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	b.title = UiStyle.label(label.to_upper(), "bouton",
		"bouton" if b.primary else "combat_commande_secondaire")
	b.title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if b.primary or b.airy else HORIZONTAL_ALIGNMENT_CENTER
	words.add_child(b.title)
	if b.airy:
		CombatUi.airy_readable(b.title)
	b.detail = UiStyle.label(hint, "legende")
	b.detail.horizontal_alignment = b.title.horizontal_alignment
	b.detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.detail.custom_minimum_size.x = 1
	words.add_child(b.detail)
	b.detail.visible = b.primary
	if b.airy:
		CombatUi.airy_readable(b.detail)
	return b


func set_label(value: String) -> void:
	set_meta("label", value)
	title.text = value.to_upper()
	tooltip_text = value + (" — " + detail.text if not detail.text.is_empty() else "")


static func _box(main: bool, active: bool, airy_: bool = false) -> StyleBoxFlat:
	if airy_:
		var airy_box := CombatUi.airy_panel(active or main)
		if not active:
			airy_box.bg_color = UiTokens.color("COMBAT_AERE_PRIMAIRE" if main else "COMBAT_AERE_COMMANDE")
			if not main:
				airy_box.border_width_bottom = 0
		return airy_box
	var box := UiStyle.flat_panel("COMMANDE_PRIMAIRE" if main else "COMMANDE_FOND",
		"TURQUOISE" if active or main else "LAITON", active)
	box.shadow_size = 0
	if main or active:
		box.border_width_left = int(UiTokens.size("combat_commande_veine"))
	return box


func _ready() -> void:
	mouse_entered.connect(func() -> void: _hovered = true)
	mouse_exited.connect(func() -> void: _hovered = false)


func _process(_delta: float) -> void:
	var pad := Manette.is_pad() and Manette.navigator != null and Manette.navigator.focus == self
	set_highlighted(not disabled and (_hovered or has_focus() or pad))


func set_highlighted(value: bool) -> void:
	if value == _active:
		return
	_active = value
	add_theme_stylebox_override("normal", _box(primary, value, airy))
	highlight_changed.emit(value)
	mark.tint = UiTokens.color("TURQUOISE" if value else "LAITON")
	mark.queue_redraw()
