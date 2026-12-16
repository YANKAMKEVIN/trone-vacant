extends SceneTree
## Planche d'expressions du marchand, tirée de son seul visage peint : bouche et sourcils déplacés
## en douceur (0 crédit, même peinture). Ordre des cases : data/deux_d/portraits.json.
## godot --headless --path . -s tools/art/expressions_marchand.gd

const SOURCE: String = "res://assets/deux_d/portraits/marchand.webp"
const OUT: String = "res://assets/deux_d/portraits/marchand_expressions.webp"
## [centre x, centre y, déplacement vers le bas (px), rayon (px)] sur le visage de 320 px.
## Bouche : courbe douce (centre x, hauteur y, demi-largeur, épaisseur en px), sans pli dans la moustache.
const MOUTH: Array = [158.0, 173.0, 27.0, 12.0]
## [centre x, centre y, déplacement vers le bas (px), rayon (px)] sur le visage de 320 px.
const INNER_BROWS: Array = [[147, 118, 1.0, 9], [169, 118, 1.0, 9]]
const OUTER_BROWS: Array = [[122, 124, 1.0, 9], [194, 124, 1.0, 9]]
const LIDS: Array = [[135, 130, 1.0, 6], [181, 130, 1.0, 6]]
## Par case : [bouche (commissures vers le bas), sourcils côté nez, sourcils côté tempe, paupières] en px.
const CELLS: Array = [
	[5.0, 0.0, 0.0, 0.0],   # neutre
	[0.0, 0.0, 0.0, 0.0],   # joie : le visage peint
	[8.0, 5.0, -3.0, 1.0],  # colère
	[15.0, -8.0, 4.0, 3.0], # tristesse
	[8.0, -7.0, -1.0, -1.0], # peur
	[5.0, 0.0, 0.0, 1.0],   # solennel
]
const COLUMNS: int = 3


func _init() -> void:
	var face := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	face.convert(Image.FORMAT_RGBA8)
	var w := face.get_width()
	var h := face.get_height()
	var sheet := Image.create_empty(w * COLUMNS, h * ceili(CELLS.size() / float(COLUMNS)), false, Image.FORMAT_RGBA8)
	for i in CELLS.size():
		var cell := _warp(face, CELLS[i])
		sheet.blit_rect(cell, Rect2i(0, 0, w, h), Vector2i(i % COLUMNS * w, floori(i / float(COLUMNS)) * h))
	sheet.save_webp(ProjectSettings.globalize_path(OUT), true, 0.93)
	quit()


static func _warp(face: Image, amounts: Array) -> Image:
	var out := face.duplicate() as Image
	var groups: Array = [INNER_BROWS, OUTER_BROWS, LIDS]
	for y in range(90, 215):
		for x in range(95, 225):
			var shift := float(amounts[0]) * _mouth(x, y)
			for g in groups.size():
				for p: Array in groups[g]:
					var d2 := Vector2(x - p[0], y - p[1]).length_squared()
					shift += float(amounts[g + 1]) * float(p[2]) * exp(-d2 / (float(p[3]) * float(p[3])))
			if absf(shift) > 0.05:
				out.set_pixel(x, y, _sample(face, x, y - shift))
	return out


## Part du déplacement de la bouche en (x, y) : les commissures descendent, le milieu remonte un peu.
static func _mouth(x: int, y: int) -> float:
	var across := (x - float(MOUTH[0])) / float(MOUTH[2])
	var down := (y - float(MOUTH[1])) / float(MOUTH[3])
	return (across * across - 0.3) * exp(-pow(across * across, 3.0) * 0.5 - down * down)


static func _sample(face: Image, x: int, y: float) -> Color:
	var low := clampi(floori(y), 0, face.get_height() - 1)
	var high := mini(low + 1, face.get_height() - 1)
	return face.get_pixel(x, low).lerp(face.get_pixel(x, high), y - floorf(y))
