class_name ScreenFrame
extends Control
## Grand cadre gravé autour de l'écran (piste « palais », d'après la maquette 1) : quatre coins à
## rosace, arêtes répétées, ornement au milieu de chaque bord. Un reflet turquoise parcourt ses
## veines lumineuses (shader léger, un seul passage). Il ne prend aucun toucher.

const PIECES: Array[String] = ["cadre_coin", "cadre_haut", "cadre_haut_milieu", "cadre_cote",
	"cadre_cote_milieu"]
const SHADER: String = "res://game/ui/screen_frame.gdshader"

var _tex: Dictionary = {}
var _scale: float = 0.72


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scale = float(UiPalace.spec().get("cadre_echelle", 0.72))
	for piece in PIECES:
		_tex[piece] = UiPalace.texture(piece)
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER)
	mat.set_shader_parameter("period", float(UiPalace.spec().get("cadre_reflet_periode", 7.0)))
	material = mat
	resized.connect(queue_redraw)


## Vrai si toutes les pièces du cadre sont là (sinon il ne dessine rien).
func complete() -> bool:
	for piece in PIECES:
		if _tex.get(piece) == null:
			return false
	return true


func _draw() -> void:
	if not complete():
		return
	var k := _scale
	var w := size.x / k
	var h := size.y / k
	# Chaque bord est dessiné à l'endroit puis en miroir (bas = haut retourné, droite = gauche).
	for flip in [Vector2(1, 1), Vector2(1, -1)]:
		draw_set_transform(Vector2(0, size.y if flip.y < 0 else 0), 0, Vector2(k, k * flip.y))
		_edge_h(w)
	for flip in [Vector2(1, 1), Vector2(-1, 1)]:
		draw_set_transform(Vector2(size.x if flip.x < 0 else 0, 0), 0, Vector2(k * flip.x, k))
		_edge_v(h)
	for sx in [1.0, -1.0]:
		for sy in [1.0, -1.0]:
			draw_set_transform(Vector2(size.x if sx < 0 else 0.0, size.y if sy < 0 else 0.0), 0,
				Vector2(k * sx, k * sy))
			draw_texture(_tex["cadre_coin"], Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)


func _edge_h(w: float) -> void:
	var corner := (_tex["cadre_coin"] as Texture2D).get_width() * 0.6
	var tile := _tex["cadre_haut"] as Texture2D
	draw_texture_rect(tile, Rect2(corner, 0, w - corner * 2.0, tile.get_height()), true)
	var mid := _tex["cadre_haut_milieu"] as Texture2D
	draw_texture(mid, Vector2((w - mid.get_width()) / 2.0, 0))


func _edge_v(h: float) -> void:
	var corner := (_tex["cadre_coin"] as Texture2D).get_height() * 0.6
	var tile := _tex["cadre_cote"] as Texture2D
	draw_texture_rect(tile, Rect2(0, corner, tile.get_width(), h - corner * 2.0), true)
	var mid := _tex["cadre_cote_milieu"] as Texture2D
	draw_texture(mid, Vector2(0, (h - mid.get_height()) / 2.0))
