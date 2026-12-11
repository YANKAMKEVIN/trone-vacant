class_name EnemyPlate
extends Button
## Plaque fine au-dessus d'un ennemi (bible UI/UX) : nom, barre de vie, effets subis, faiblesses
## connues. Pendant le choix de la cible, elle se touche (cible ≥ 128 px avec le corps de
## l'ennemi) et montre l'aperçu : la part de vie que l'attaque devrait enlever et l'effet possible.

var uid: String = ""
var _name: Label
var _hp: GaugeBar
var _effects: EffectRow
var _hint: Label


func _init(c: Combatant) -> void:
	uid = c.uid
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(UiTokens.size("combat_plaque_largeur"), UiTokens.size("cible_min"))
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_END
	col.add_theme_constant_override("separation", 4)
	add_child(col)
	_hint = UiStyle.label("", "legende")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_hint)
	_name = UiStyle.label(c.display_name, "texte", "legende")
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_name)
	_hp = GaugeBar.new("vie")
	col.add_child(_hp)
	_effects = EffectRow.new()
	_effects.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_effects)
	refresh(c, [], false)


func refresh(c: Combatant, known_weaknesses: Array, animate: bool = true) -> void:
	_hp.set_ratio(c.hp_ratio(), animate)
	_effects.show_effects(c)
	var weak: Array[String] = []
	for e: String in known_weaknesses:
		weak.append(String((BattleCatalog.shared().imprints.get(e, {}) as Dictionary).get("nom",
			e.capitalize())))
	_name.text = c.display_name + (I18n.t("  ·  faible : ") + ", ".join(weak) if not weak.is_empty() else "")
	visible = c.is_up()


## Aperçu de la cible : part de vie enlevée et effet possible en mots ; "" pour l'effacer.
func show_preview(loss_ratio: float, words: String) -> void:
	_hp.set_preview(loss_ratio)
	_hint.text = words
	_hint.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))
