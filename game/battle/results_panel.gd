class_name ResultsPanel
extends Control
## Bilan de fin de combat (bible UI/UX) : le résultat, la durée, l'état de l'équipe, l'expérience
## gagnée et les montées de niveau, et les faiblesses connues des ennemis rencontrés. Un toucher
## sur le bouton le ferme ; en défaite, le bouton reprend à la dernière sauvegarde, sauf à
## l'entraînement (« À TERRE », l'histoire continue).

signal closed

const WIDTH: float = 760.0

var results: Dictionary
var button: Button
var scroll: ScrollContainer
var rows: VBoxContainer


static func create(results_: Dictionary, catalog: BattleCatalog, enemies: Array) -> ResultsPanel:
	var p := ResultsPanel.new()
	p.name = "Bilan"
	p.results = results_
	p._build(catalog, enemies)
	return p


func _build(catalog: BattleCatalog, enemies: Array) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	PadNavigator.screen_root(self)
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
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	box.add_child(outer)
	scroll = ScrollContainer.new()
	scroll.name = "Defilement"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	rows = col
	var drill := bool(results.get("entrainement", false))
	var held := won and bool(results.get("objectif_tenu", false))
	var heading := I18n.t("OBJECTIF TENU") if held else I18n.t("VICTOIRE")
	var stopped := bool(results.get("entrainement_arrete", false))
	if stopped: heading = I18n.t("EXERCICE TERMINÉ")
	var title := UiStyle.label(heading if won or stopped else (I18n.t("À TERRE") if drill else I18n.t("DÉFAITE")), "titre",
		"titre_ecran")
	if not won and not stopped:
		title.add_theme_color_override("font_color", UiTokens.color("BRAISE"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(title)
	var turns := int(results.get("tours", 0))
	var sub := UiStyle.label(I18n.t("En %d tour%s") % [turns, "s" if turns > 1 else ""], "legende")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(sub)
	if held and not str(results.get("objectif_nom", "")).is_empty():
		var goal := UiStyle.label(str(results["objectif_nom"]), "legende")
		goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		outer.add_child(goal)
	scroll.add_child(col)
	outer.add_child(scroll)
	for member: Dictionary in results.get("equipe", []):
		var name_ := String(catalog.fighters.get(member["id"], {}).get("nom", member["id"]))
		col.add_child(_row(name_, I18n.t("%d / %d PV") % [int(member["pv"]), int(member["pv_max"])],
			int(member["pv"]) <= 0))
	for line: Dictionary in results.get("progression", []):
		_progress_rows(col, catalog, line)
	var known: Dictionary = results.get("bestiaire", {})
	for id: String in enemies:
		var weak: Array = known.get(id, [])
		if not weak.is_empty():
			var name_ := String(catalog.fighters.get(id, {}).get("nom", id))
			col.add_child(_row(name_, I18n.t("Faible : ") + ", ".join(weak.map(
				func(w: Variant) -> String: return String((catalog.imprints.get(String(w), {}) as Dictionary).get("nom",
					String(w).capitalize())))), false, true))
	button = UiStyle.button(I18n.t("Continuer") if won or drill else I18n.t("Reprendre"), Vector2(WIDTH - 80, 0))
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
	# Le bouton reste hors du défilement : il ne sort jamais de l'écran, quelle que soit la longueur du bilan.
	outer.add_child(button)
	_fit_scroll.call_deferred()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, UiTokens.duration("panneau_max"))


## Hauteur du défilement : le contenu, borné à 55 % de l'écran (le bouton Continuer reste visible).
func _fit_scroll() -> void:
	if scroll == null or not is_inside_tree():
		return
	scroll.custom_minimum_size.y = minf(rows.get_combined_minimum_size().y, get_viewport_rect().size.y * 0.55)


## Expérience gagnée par un compagnon, et sa montée de niveau (gains de caractéristiques).
func _progress_rows(col: VBoxContainer, catalog: BattleCatalog, line: Dictionary) -> void:
	if int(line.get("gain", 0)) <= 0:
		return
	var name_ := TeamModel.text("xp_de", {"nom": catalog.fighters.get(line["id"], {}).get("nom",
		line["id"])})
	var after := int(line.get("apres", 0))
	if after <= int(line.get("avant", 0)):
		col.add_child(_row(name_, TeamModel.text("xp_gagnee", {"n": line["gain"]}), false, true))
		return
	var gained := TeamModel.text("xp_gagnee", {"n": line["gain"]})
	col.add_child(_row(name_, gained + " · " + TeamModel.text("monte", {"n": after}), false, true))
	var names: Dictionary = (TeamModel.ui().get("textes", {}) as Dictionary).get("stats", {})
	var parts: Array[String] = []
	var stats: Dictionary = line.get("stats", {})
	for key: String in ["pv"] + names.keys():
		if stats.has(key):
			var label := TeamModel.text("pv") if key == "pv" else String(names[key])
			parts.append("%s +%d" % [label, int(stats[key])])
	var rules := Progression.shared()
	if rules.mastery_points(after) > rules.mastery_points(int(line["avant"])):
		parts.append(TeamModel.text("point_maitrise"))
	var detail := UiStyle.label(" · ".join(parts), "legende")
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_color_override("font_color", UiTokens.color("OR"))
	col.add_child(detail)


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
