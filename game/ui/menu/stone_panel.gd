class_name StonePanel
extends Control
## Palais (maquette 3 validée) : la plaque peinte de bronze et de verre sombre ([UiPalace]).
## Sinon, matière des écrans du menu du royaume (bible : « plaques de pierre rouge, filets d'or ») :
## le marbre rouge veiné d'or du sol de la salle du trône (même main artistique, aucun asset de
## plus), assombri par le jeton PIERRE_ROUGE, sous un double cadre or et laiton à coins coupés.

const STONE: String = "res://assets/decor/salle_du_trone/textures/sol.jpg"
## Une dalle du marbre, sans les joints dorés de la texture.
const STONE_REGION: Rect2 = Rect2(40, 40, 430, 430)


func _ready() -> void:
	add_stone(self)


## Place d'un écran du menu (Réglages, Équipe, Sac) : à droite du bouton retour, en dedans du
## grand cadre gravé du palais. [param width] < 0 = toute la largeur restante, sinon centré.
static func screen_rect(view: Vector2, width: float = -1.0) -> Rect2:
	var margin := UiTokens.size("marge_ecran")
	var inset := margin * (1.15 if UiStyle.palace() else 0.5)
	var left := margin * (2.4 if UiStyle.palace() else 1.5) + UiTokens.size("menu_bouton")
	var right := margin * (1.3 if UiStyle.palace() else 1.0)
	var r := Rect2(left, inset, view.x - left - right, view.y - inset * 2.0)
	if width > 0.0 and width < r.size.x:
		r.position.x += (r.size.x - width) / 2.0
		r.size.x = width
	return r


## Pose la pierre derrière le dessin de [param panel] (qui garde ses enfants par-dessus).
static func add_stone(panel: Control) -> void:
	if UiStyle.palace():
		var plate := Panel.new()
		plate.name = "Plaque"
		plate.add_theme_stylebox_override("panel", UiStyle.panel())
		plate.set_anchors_preset(Control.PRESET_FULL_RECT)
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.show_behind_parent = true
		panel.add_child(plate)
		panel.move_child(plate, 0)
		return
	var stone := TextureRect.new()
	stone.name = "Pierre"
	var atlas := AtlasTexture.new()
	atlas.atlas = load(STONE)
	atlas.region = STONE_REGION
	stone.texture = atlas
	stone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stone.stretch_mode = TextureRect.STRETCH_SCALE
	stone.modulate = UiTokens.color("PIERRE_ROUGE")
	stone.set_anchors_preset(Control.PRESET_FULL_RECT)
	stone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stone.show_behind_parent = true
	panel.add_child(stone)
	panel.move_child(stone, 0)


func _draw() -> void:
	draw_frame(self, Rect2(Vector2.ZERO, size))


## Ombre portée, filet OR épais et filet LAITON intérieur, coins coupés.
static func draw_frame(ci: CanvasItem, r: Rect2) -> void:
	if UiStyle.palace():
		return
	var cut := UiTokens.size("coin_coupe") * 1.6
	var s := r.size
	var shadow := PackedVector2Array([Vector2(cut, 8), Vector2(s.x - cut + 8, 8), Vector2(s.x + 8, cut + 8),
		Vector2(s.x + 8, s.y + 8), Vector2(8, s.y + 8)])
	ci.draw_colored_polygon(shadow, Color(0, 0, 0, 0.35))
	_cut_rect(ci, r, cut, UiTokens.color("OR"), 3.0)
	_cut_rect(ci, r.grow(-9.0), cut * 0.7, UiTokens.color("LAITON"), 1.5)


static func _cut_rect(ci: CanvasItem, r: Rect2, cut: float, color: Color, width: float) -> void:
	var p := r.position
	var e := r.end
	ci.draw_polyline(PackedVector2Array([Vector2(p.x + cut, p.y), Vector2(e.x - cut, p.y), Vector2(e.x, p.y + cut),
		Vector2(e.x, e.y - cut), Vector2(e.x - cut, e.y), Vector2(p.x + cut, e.y), Vector2(p.x, e.y - cut),
		Vector2(p.x, p.y + cut), Vector2(p.x + cut, p.y)]), color, width, true)
