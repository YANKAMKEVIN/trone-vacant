class_name KamePlaque
extends Control
## Plaque de Kamé (menu du royaume, « Sceau solaire ») : pierre rouge du palais encadrée d'or,
## portrait en médaillon avec ses rayons, nom, maison et niveau, chevron, quatre cases gravées
## (chapitre, lieu, temps, Cauris), puis l'objet de l'histoire en bas.
## Matière : [StonePanel] (marbre rouge veiné d'or de la salle du trône, cadre or et laiton).

const MASK: Shader = preload("res://game/ui/menu/disc_mask.gdshader")

var hero: Dictionary = {}
var _portrait_center: Vector2 = Vector2.ZERO


static func create(hero_card: Dictionary) -> KamePlaque:
	var p := KamePlaque.new()
	p.name = "PlaqueKame"
	p.hero = hero_card
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _ready() -> void:
	clip_contents = false
	StonePanel.add_stone(self)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pad := UiTokens.size("marge_interne") * 1.5
	column.offset_left = pad
	column.offset_right = -pad
	column.offset_top = pad
	column.offset_bottom = -pad
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.75))
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	var portrait_side := UiTokens.size("plaque_portrait")
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = load(str(hero.get("portrait", ""))) if ResourceLoader.exists(str(hero.get("portrait", ""))) else null
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(portrait_side, portrait_side)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var material := ShaderMaterial.new()
	material.shader = MASK
	portrait.material = material
	column.add_child(_spacer(pad * 0.5))
	column.add_child(portrait)
	var title := UiStyle.label(str(hero.get("nom", "")).to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(5))
	title.add_theme_font_size_override("font_size", UiTokens.font_size("lieu"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var house := UiStyle.label(I18n.t("%s · Niveau %d") % [hero.get("maison", ""), int(hero.get("niveau", 1))], "texte", "legende")
	house.add_theme_font_size_override("font_size", UiTokens.font_size("legende") + 4)
	house.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(house)
	if UiStyle.palace():
		var rail := PalaceDraw.rail_strip()
		rail.custom_minimum_size.y = 26.0
		column.add_child(rail)
	else:
		column.add_child(_spacer(26.0))
	var texts: Dictionary = KingdomMenuModel.data().get("textes", {})
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", int(UiTokens.size("espacement")))
	grid.add_theme_constant_override("v_separation", int(UiTokens.size("espacement")))
	for key in ["chapitre", "lieu", "temps", "cauris"]:
		grid.add_child(_cell(str(texts.get(key, key)), str(hero.get(key, ""))))
	column.add_child(grid)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(fill)
	var item := UiStyle.label("◆  " + str(hero.get("objet_histoire", "")), "texte", "legende")
	item.add_theme_font_override("font", UiStyle.font(UiStyle.BOLD_FONT))
	item.add_theme_font_size_override("font_size", UiTokens.font_size("legende") + 2)
	item.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.visible = not str(hero.get("objet_histoire", "")).is_empty()
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(item)
	portrait.item_rect_changed.connect(func() -> void:
		_portrait_center = portrait.position + column.position + portrait.size / 2.0
		queue_redraw())


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Case gravée : titre en petites capitales, valeur en gras.
func _cell(caption: String, value: String) -> PanelContainer:
	var cell := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = UiTokens.color("PIERRE_ROUGE_SOMBRE") if not UiStyle.palace() else Color(0.06, 0.055, 0.05, 0.7)
	box.border_color = UiTokens.color("LAITON")
	box.set_border_width_all(maxi(1, roundi(UiTokens.size("filet"))))
	box.content_margin_top = 8
	box.content_margin_bottom = 10
	cell.add_theme_stylebox_override("panel", box)
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var cap := UiStyle.label(caption.to_upper(), "legende")
	cap.add_theme_font_override("font", UiStyle.spaced_title_font(3))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var val := UiStyle.label(value, "bouton", "locuteur")
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Un nom de lieu long passe à la ligne : coupé, on lisait « Appartements d… ».
	val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	val.max_lines_visible = 2
	v.add_child(cap)
	v.add_child(val)
	cell.add_child(v)
	return cell


func _draw() -> void:
	var gold := UiTokens.color("OR")
	var brass := UiTokens.color("LAITON")
	StonePanel.draw_frame(self, Rect2(Vector2.ZERO, size))
	if _portrait_center != Vector2.ZERO and UiStyle.palace():
		# Palais : le portrait dans le médaillon à l'anneau turquoise (maquette 1, validé).
		var radius := UiTokens.size("plaque_portrait") / 2.0
		PalaceDraw.disc(self, _portrait_center, radius * 1.3, 0.0, 1.0)
	elif _portrait_center != Vector2.ZERO:
		var pr := UiTokens.size("plaque_portrait") / 2.0
		for i in 36:
			var d := Vector2.RIGHT.rotated(i * TAU / 36.0 + 0.04)
			var long := 1.55 if i % 2 == 0 else 1.32
			draw_line(_portrait_center + d * pr * 1.12, _portrait_center + d * pr * long,
				Color(gold, 0.35), 5.0 if i % 2 == 0 else 3.0, true)
		draw_circle(_portrait_center, pr + 10.0, brass.darkened(0.2))
		draw_arc(_portrait_center, pr + 10.0, 0, TAU, 96, gold, 3.0, true)
		draw_circle(_portrait_center, pr + 2.0, UiTokens.color("MEDAILLON_COEUR"))
		EngravedIcon.chevron(self, Vector2(size.x / 2.0, _portrait_center.y + pr + 152.0), size.x * 0.32,
			brass, UiTokens.color("TURQUOISE"), 1.5)

