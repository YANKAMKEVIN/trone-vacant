class_name EffectRow
extends HBoxContainer
## Effets subis, en petites pastilles : une couleur d'élément et toujours un mot (la couleur ne
## porte jamais seule l'information), avec les tours restants.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)


func show_effects(c: Combatant, catalog: BattleCatalog = null) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var source := catalog if catalog != null else BattleCatalog.shared()
	for id: String in c.effects:
		var data := source.effect(id)
		var turns := int((c.effects[id] as Dictionary).get("turns", 0))
		var text := String(data.get("nom", id)) + (" %d" % turns if turns > 0 else "")
		var chip := PanelContainer.new()
		var style := UiStyle.flat_panel("NUIT_FORTE", "LAITON")
		style.border_color = UiTokens.element_color(String(data.get("element", "")))
		style.content_margin_top = 0
		style.content_margin_bottom = 0
		style.content_margin_left = 8
		style.content_margin_right = 8
		chip.add_theme_stylebox_override("panel", style)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := UiStyle.label(text, "legende")
		l.add_theme_color_override("font_color", UiTokens.element_color(String(data.get("element", ""))).lightened(0.2))
		chip.add_child(l)
		add_child(chip)
