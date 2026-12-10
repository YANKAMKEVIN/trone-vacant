class_name CampWidgets
extends RefCounted
## Pièces communes des écrans du foyer et de la forge, habillées comme les menus du royaume
## (palais : plaque peinte, pastilles, rails ; bible sinon) : cadre centré, en-tête à icône
## gravée, ligne de coût (ce qu'on a / ce qu'il faut), fiche d'une ligne.

## Largeur d'un écran du foyer ou de la forge (px de référence) [D].
const WIDTH: float = 1560.0


## Cadre de pierre centré, sous le bouton du menu (caché pendant une scène).
static func frame(view: Vector2) -> StonePanel:
	var panel := StonePanel.new()
	panel.name = "Cadre"
	var margin := UiTokens.size("marge_ecran")
	var w := minf(WIDTH, view.x - margin * 2.0)
	panel.position = Vector2((view.x - w) / 2.0, margin * 0.8)
	panel.size = Vector2(w, view.y - margin * 1.6)
	return panel


## Contenu du cadre : une colonne avec ses marges.
static func body(panel: Control) -> VBoxContainer:
	var pad := UiTokens.size("marge_interne")
	var column := VBoxContainer.new()
	column.name = "Contenu"
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = pad * 2.0
	column.offset_right = -pad * 2.0
	column.offset_top = pad * 1.5
	column.offset_bottom = -pad * 1.5
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	panel.add_child(column)
	return column


## En-tête : icône gravée [param icon], titre, sous-titre (le lieu) ; rend la ligne et son
## étiquette de droite (Cauris), vide.
static func header(icon: String, title: String, subtitle: String) -> Array:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	head.add_child(engraved(icon, 76.0))
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_theme_constant_override("separation", 0)
	var t := UiStyle.label(title, "titre", "titre_ecran")
	t.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	names.add_child(t)
	if not subtitle.is_empty():
		var sub := UiStyle.label(subtitle, "legende")
		names.add_child(sub)
	head.add_child(names)
	var right := UiStyle.label("", "texte")
	right.name = "Cauris"
	right.add_theme_color_override("font_color", UiTokens.color("OR"))
	head.add_child(right)
	return [head, right]


## Icône gravée dans un anneau d'or (côté [param side]).
static func engraved(kind: String, side: float) -> Control:
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(side, side)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.draw.connect(func() -> void:
		var c := Vector2(side, side) / 2.0
		icon.draw_arc(c, side * 0.47, 0, TAU, 48, UiTokens.color("OR"), 2.0, true)
		EngravedIcon.draw(icon, kind, c, side * 0.55, UiTokens.color("LAITON"), 2.5))
	return icon


## Filet sous un titre (rail peint du palais, ou trait d'or).
static func rule() -> Control:
	if UiStyle.palace():
		return PalaceDraw.rail_strip()
	var line := ColorRect.new()
	line.color = Color(UiTokens.color("OR"), 0.7)
	line.custom_minimum_size = Vector2(0, 2)
	return line


## Ligne de coût : « 2 Herbes d'altitude (3) · 60 Cauris (140) » ; ce qui manque en braise.
static func cost_line(needs: Dictionary, party: PartyState, cauris: int = 0) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.name = "Cout"
	flow.add_theme_constant_override("h_separation", int(UiTokens.size("espacement")))
	for item: String in needs:
		var have := party.count(item)
		flow.add_child(_part("%d %s" % [int(needs[item]), BagModel.item(item).nom], have,
			have >= int(needs[item])))
	if cauris > 0:
		flow.add_child(_part(CraftCatalog.shared().text("cauris", {"n": cauris}), party.cauris,
			party.cauris >= cauris))
	return flow


static func _part(what: String, have: int, enough: bool) -> Label:
	var l := UiStyle.label("%s (%d)" % [what, have], "legende")
	l.add_theme_color_override("font_color", UiTokens.color("IVOIRE") if enough else UiTokens.color("BRAISE"))
	return l


## Fiche d'une ligne (recette, arme) : panneau de la piste, contenu en rangée.
static func card(node_name: String) -> Array:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.add_theme_stylebox_override("panel", UiStyle.card(false))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	panel.add_child(row)
	return [panel, row]


## Bouton d'action d'une fiche.
static func action(text: String, node_name: String, on_press: Callable) -> Button:
	var b := UiStyle.button(text, Vector2(260, UiTokens.size("cible_min") * 0.75))
	b.name = node_name
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(on_press)
	return b


## Rend [param b] utilisable ou non ; éteint, il pâlit (le palais peint ses deux états de près).
static func set_enabled(b: Button, on: bool) -> void:
	b.disabled = not on
	b.modulate.a = 1.0 if on else 0.45


## Message d'or sous les actions (« Baume fabriqué. »).
static func message() -> Label:
	var l := UiStyle.label("", "texte")
	l.name = "Message"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", UiTokens.color("OR"))
	return l


static func thousands(n: int) -> String:
	var digits := str(n)
	var out := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			out += " "
		out += digits[i]
	return out
