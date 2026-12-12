class_name MotionMap
extends Control
## La carte du voyage d'une cinématique ([MotionCards], [ChapterCards]) : le royaume d'après
## `data/monde/carte.json` (fleuve, affluent, mer au sud, routes, régions et leurs petits signes
## peints : monts, forêts, lacs, savanes), puis le trajet du chapitre qui se trace, une lueur à
## sa tête, et les noms des régions qui s'allument. Elle suit le même cadrage que le tableau
## (zoom, glissement). Avec une carte peinte (`carte.image`), seuls le trajet et les noms se
## dessinent par-dessus.

const MAP_SIZE: Vector2 = ChapterCards.MAP_SIZE
## Couleurs d'encre de la carte dessinée [D] (parchemin ocre, encre brune, fleuve bleu-vert).
const PARCHMENT: Color = Color("d9c29a")
const PARCHMENT_EDGE: Color = Color("8d6a43")
const INK: Color = Color("3b2614")
const RIVER: Color = Color("2f6f78")
const SEA: Color = Color("3d6e7c")
## Couleur du trajet de chaque héros (la région d'arrivée est aussi nommée : jamais la couleur seule).
const HERO_COLORS: Dictionary = {"kame": Color("a8321e"), "sika": Color("137a70")}

var state: Dictionary = {}
var painted: bool = false
var _view: Vector2 = Vector2.ZERO
var _paper: Texture2D
var _grain: NoiseTexture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	painted = not str((ChapterCards.data().get("carte", {}) as Dictionary).get("image", "")).is_empty()
	_paper = _paper_texture()
	_grain = NoiseTexture2D.new()
	_grain.width = 512
	_grain.height = 288
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.09
	_grain.noise = noise
	visible = false


## [param dim] (0..1) : un carton se pose sur la carte, qui s'efface à moitié derrière lui.
func apply(map: Dictionary, view: Vector2, dim: float = 0.0) -> void:
	state = map
	_view = view
	size = view
	visible = not map.is_empty() and float(map.get("alpha", 0.0)) > 0.0
	if visible:
		modulate = Color(1, 1, 1, float(map.alpha)).lerp(Color(0.55, 0.55, 0.55, float(map.alpha)), dim)
		queue_redraw()


## Rectangle du tableau 16:9 à l'écran (cadrage « couvrir », puis zoom et glissement).
func image_rect() -> Rect2:
	var aspect := 16.0 / 9.0
	var cover := Vector2(_view.x, _view.x / aspect) if _view.x / maxf(1.0, _view.y) > aspect else Vector2(_view.y * aspect, _view.y)
	var scaled := cover * float(state.get("zoom", 1.0))
	var off: Vector2 = state.get("offset", Vector2.ZERO)
	return Rect2((_view - scaled) * 0.5 + Vector2(off.x * _view.x, off.y * _view.y), scaled)


## Point du repère de la carte → écran.
func to_screen(p: Vector2) -> Vector2:
	var img := image_rect()
	var frame := ChapterCards.frame_rect()
	return img.position + img.size * (frame.position + frame.size * p / MAP_SIZE)


func _draw() -> void:
	if state.is_empty():
		return
	var k := image_rect().size.x / 2752.0
	if not painted:
		_draw_kingdom(k)
	for r: Variant in state.get("routes", []):
		if r is Dictionary:
			_draw_route(r, float(state.get("progres", 0.0)), k)
	var font := UiStyle.font(UiStyle.TITLE_FONT)
	var font_size := int(maxf(26.0, 46.0 * k))
	for n: Variant in state.get("noms", []):
		var name := n as Dictionary
		if float(name.alpha) <= 0.0:
			continue
		var at := to_screen(_vec(name.position))
		draw_circle(at, 9.0 * maxf(1.0, k), Color(INK if not painted else UiTokens.color("IVOIRE"), float(name.alpha)))
		draw_arc(at, 20.0 * maxf(1.0, k), 0.0, TAU, 40, Color(INK if not painted else UiTokens.color("OR"), float(name.alpha)), 3.0, true)
		_label(font, at + Vector2(0.0, -34.0 * maxf(1.0, k)), str(name.texte), font_size, float(name.alpha))


func _draw_kingdom(k: float) -> void:
	draw_texture_rect(_paper, image_rect(), false)
	draw_texture_rect(_grain, image_rect(), false, Color(1, 1, 1, 0.07))
	var map := Journey.map_data()
	# La mer au sud, sous l'embouchure.
	var shore := to_screen(Vector2(0.0, 668.0)).y
	var img := image_rect()
	var sea := PackedVector2Array()
	for i in 41:
		var x := img.position.x + img.size.x * i / 40.0
		sea.append(Vector2(x, shore + sin(i * 1.7) * 10.0 * k))
	sea.append(img.end)
	sea.append(Vector2(img.position.x, img.end.y))
	draw_colored_polygon(sea, Color(SEA, 0.85))
	var river: Dictionary = map.get("fleuve", {})
	_ink_line(river.get("trace", []), RIVER, 26.0 * k)
	_ink_line(river.get("affluent_de_la_source", []), RIVER, 14.0 * k)
	var regions: Dictionary = map.get("regions", {})
	for route: Dictionary in map.get("routes", []):
		var a: Dictionary = regions.get(str(route.get("de", "")), {})
		var b: Dictionary = regions.get(str(route.get("a", "")), {})
		if not a.is_empty() and not b.is_empty():
			draw_dashed_line(to_screen(_vec(a.position)), to_screen(_vec(b.position)), Color(INK, 0.28), 3.0 * maxf(1.0, k), 14.0 * k)
	for id: String in regions:
		_draw_signs(id, _vec(regions[id].position), k)
	var frame := ChapterCards.frame_rect()
	var rect := Rect2(img.position + img.size * frame.position, img.size * frame.size)
	draw_rect(rect, Color(INK, 0.55), false, 4.0 * maxf(1.0, k))
	draw_rect(rect.grow(-14.0 * k), Color(INK, 0.35), false, 2.0)
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		_lozenge(corner, 20.0 * k, Color(INK, 0.6))


## Petits signes peints de chaque région, à graine fixe : monts, collines, arbres, lacs, herbes.
func _draw_signs(id: String, center: Vector2, k: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var kind: String = {"monts_voiles": "mont", "hautes_terres": "colline", "collines_de_fer": "colline",
		"foret_des_racines": "arbre", "grand_fleuve": "arbre", "source": "arbre",
		"lacs_de_brume": "lac", "hautes_savanes": "herbe"}.get(id, "")
	if kind.is_empty():
		var c := to_screen(center)
		draw_rect(Rect2(c - Vector2(22, 16) * k, Vector2(44, 32) * k), Color(Color("7a2f1c"), 0.8))
		return
	for i in 14:
		var p := to_screen(center + Vector2(rng.randf_range(-70.0, 70.0), rng.randf_range(-48.0, 48.0)))
		var s := rng.randf_range(16.0, 30.0) * k
		match kind:
			"mont":
				draw_colored_polygon(PackedVector2Array([p + Vector2(-s, s * 0.6), p + Vector2(0, -s), p + Vector2(s, s * 0.6)]), Color(INK, 0.32))
				draw_polyline(PackedVector2Array([p + Vector2(-s * 0.3, -s * 0.4), p + Vector2(0, -s), p + Vector2(s * 0.3, -s * 0.4)]), Color(1, 1, 1, 0.6), 2.0)
			"colline":
				draw_arc(p, s * 0.8, PI, TAU, 12, Color(INK, 0.45), 3.0, true)
			"arbre":
				draw_circle(p, s * 0.45, Color(Color("2f4a26"), 0.55))
			"lac":
				draw_set_transform(p, 0.0, Vector2(1.6, 0.7))
				draw_circle(Vector2.ZERO, s * 0.5, Color(RIVER, 0.4))
				draw_set_transform(Vector2.ZERO)
			"herbe":
				draw_line(p, p + Vector2(-s * 0.2, -s * 0.5), Color(INK, 0.4), 2.0)
				draw_line(p, p + Vector2(s * 0.2, -s * 0.5), Color(INK, 0.4), 2.0)


## Le trajet jusqu'à [param progress] (0..1, à la longueur parcourue) : halo, trait, lueur en tête.
func _draw_route(route: Dictionary, progress: float, k: float) -> void:
	var pts := PackedVector2Array()
	for p: Variant in route.get("points", []):
		pts.append(to_screen(_vec(p)))
	var shown := partial(pts, progress)
	if shown.size() < 2:
		return
	var color: Color = HERO_COLORS.get(str(route.get("heros", "")), UiTokens.color("OR"))
	draw_polyline(shown, Color(UiTokens.color("OR"), 0.35), 18.0 * maxf(1.0, k), true)
	draw_polyline(shown, color, 7.0 * maxf(1.0, k), true)
	var head := shown[shown.size() - 1]
	draw_circle(head, 26.0 * maxf(1.0, k), Color(UiTokens.color("OR"), 0.25))
	draw_circle(head, 11.0 * maxf(1.0, k), UiTokens.color("OR"))


## Les premiers points d'une ligne brisée jusqu'à la part [param t] de sa longueur.
static func partial(pts: PackedVector2Array, t: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	if pts.size() < 2:
		return out
	var total := 0.0
	for i in pts.size() - 1:
		total += pts[i].distance_to(pts[i + 1])
	var left := total * clampf(t, 0.0, 1.0)
	out.append(pts[0])
	for i in pts.size() - 1:
		var step := pts[i].distance_to(pts[i + 1])
		if left <= step:
			if left > 0.0:
				out.append(pts[i].lerp(pts[i + 1], left / maxf(0.001, step)))
			return out
		out.append(pts[i + 1])
		left -= step
	return out


func _ink_line(points: Array, color: Color, width: float) -> void:
	var line := PackedVector2Array()
	for p: Variant in points:
		line.append(to_screen(_vec(p)))
	if line.size() >= 2:
		draw_polyline(line, Color(color, 0.35), width * 1.8, true)
		draw_polyline(line, color, width, true)


func _lozenge(at: Vector2, r: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), color)


func _label(font: Font, at: Vector2, text: String, font_size: int, alpha: float) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var color := Color(INK, alpha) if not painted else Color(UiTokens.color("IVOIRE"), alpha)
	var outline := Color(PARCHMENT, alpha * 0.9) if not painted else Color(0, 0, 0, alpha * 0.85)
	draw_string_outline(font, at - Vector2(width * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 10, outline)
	draw_string(font, at - Vector2(width * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


static func _paper_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, PARCHMENT)
	g.set_color(1, PARCHMENT_EDGE)
	g.add_point(0.6, PARCHMENT.darkened(0.08))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 512
	tex.height = 288
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.05, 1.05)
	return tex


static func _vec(p: Variant) -> Vector2:
	var a: Array = p if p is Array else [0.0, 0.0]
	return Vector2(float(a[0]), float(a[1]))
