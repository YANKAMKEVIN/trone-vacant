class_name ResultsPanel
extends Control
## Bilan de fin de combat (bible UI/UX) : le résultat, la durée, l'état de l'équipe et les
## faiblesses connues des ennemis rencontrés. Un toucher sur le bouton le ferme ; en défaite, le
## bouton reprend à la dernière sauvegarde, sauf à l'entraînement (« À TERRE », l'histoire continue).

signal closed

const WIDTH: float = 760.0

var results: Dictionary
var button: Button


static func create(results_: Dictionary, catalog: BattleCatalog, enemies: Array) -> ResultsPanel:
	var p := ResultsPanel.new()
	p.name = "Bilan"
	p.results = results_
	p._build(catalog, enemies)
	return p


func _build(catalog: BattleCatalog, enemies: Array) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color(UiTokens.color("NUIT"), 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var won := String(results.get("resultat", "")) == "victoire"
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UiStyle.panel("NUIT", "OR" if won else "BRAISE"))
	box.custom_minimum_size.x = WIDTH
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	box.add_child(col)
	var drill := bool(results.get("entrainement", false))
	var title := UiStyle.label("VICTOIRE" if won else ("À TERRE" if drill else "DÉFAITE"), "titre",
		"titre_ecran")
	if not won:
		title.add_theme_color_override("font_color", UiTokens.color("BRAISE"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var turns := int(results.get("tours", 0))
	var sub := UiStyle.label("En %d tour%s" % [turns, "s" if turns > 1 else ""], "legende")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	for member: Dictionary in results.get("equipe", []):
		var name_ := String(catalog.fighters.get(member["id"], {}).get("nom", member["id"]))
		col.add_child(_row(name_, "%d / %d PV" % [int(member["pv"]), int(member["pv_max"])],
			int(member["pv"]) <= 0))
	var known: Dictionary = results.get("bestiaire", {})
	for id: String in enemies:
		var weak: Array = known.get(id, [])
		if not weak.is_empty():
			var name_ := String(catalog.fighters.get(id, {}).get("nom", id))
			col.add_child(_row(name_, "Faible : " + ", ".join(weak.map(
				func(w: Variant) -> String: return String(w).capitalize())), false, true))
	button = UiStyle.button("Continuer" if won or drill else "Reprendre", Vector2(WIDTH - 80, 0))
	button.name = "Fermer"
	button.pressed.connect(func() -> void:
		UiStyle.vibrate("toucher")
		closed.emit())
	if UiStyle.glass():
		UiStyle.tint_button(button, UiSkin.color(UiStyle.skin, "veine") if won else UiTokens.color("BRAISE"))
		title.add_theme_color_override("font_color", UiSkin.color(UiStyle.skin, "cadre") if won
			else UiTokens.color("BRAISE"))
	elif bool(UiSkin.spec(UiStyle.skin).get("plat", false)):
		# Piste plate : l'action principale est dorée, texte sombre (comme Pokemake).
		var accent := UiSkin.color(UiStyle.skin, "choisi")
		UiStyle.tint_button(button, accent if won else UiTokens.color("BRAISE"))
		button.add_theme_color_override("font_color", UiSkin.color(UiStyle.skin, "texte_choisi"))
		title.add_theme_color_override("font_color", accent if won else UiTokens.color("BRAISE"))
	col.add_child(button)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, UiTokens.duration("panneau_max"))


func _row(left: String, right: String, fallen: bool, lore: bool = false) -> HBoxContainer:
	var row := HBoxContainer.new()
	var a := UiStyle.label(left, "texte")
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b := UiStyle.label(right, "legende" if lore else "texte")
	if fallen:
		b.add_theme_color_override("font_color", UiTokens.color("BRAISE"))
	elif lore:
		b.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))
	row.add_child(a)
	row.add_child(b)
	return row
