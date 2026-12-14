extends GutTest
## Aucune poche de fond blanc enfermée dans une silhouette (retour du 14/12 : le blanc entre le bras
## et le corps, resté du fond de la génération). Les matières claires peintes (tablier, poil, cheveux
## blancs) ne montent jamais au blanc pur : 246 sur les trois canaux. Correctif : `nettoyer_planche.py --trous`.

const DIR := "res://assets/deux_d/figures/"
const PURE_WHITE := 246
const MIN_POCKET := 8  # pixels, à demi-résolution


func _sheets() -> PackedStringArray:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at(DIR):
		if file.ends_with(".webp"):
			out.append(file)
	return out


## Plus grande tache de blanc pur (pixels à demi-résolution) de [param image].
func _largest_pocket(source: Image) -> int:
	# Une copie : sans écran, `get_image()` rend l'image même de la texture. La réduire sur place
	# rendait toutes les planches deux fois trop petites pour les tests suivants (vu en CI le 14/12).
	var image := source.duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	image.resize(image.get_width() / 2, image.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	var w := image.get_width()
	var h := image.get_height()
	var data := image.get_data()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var best := 0
	for start in range(w * h):
		if seen[start] == 1 or not _is_white(data, start):
			continue
		var size := 0
		var stack := PackedInt32Array([start])
		seen[start] = 1
		while not stack.is_empty():
			var at: int = stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			size += 1
			var x := at % w
			for next in [at - 1 if x > 0 else -1, at + 1 if x < w - 1 else -1, at - w, at + w]:
				if next >= 0 and next < w * h and seen[next] == 0 and _is_white(data, next):
					seen[next] = 1
					stack.append(next)
		best = maxi(best, size)
	return best


func _is_white(data: PackedByteArray, index: int) -> bool:
	var o := index * 4
	return data[o + 3] > 128 and mini(data[o], mini(data[o + 1], data[o + 2])) >= PURE_WHITE


func test_no_sheet_holds_a_white_pocket() -> void:
	for file in _sheets():
		var image := (load(DIR + file) as Texture2D).get_image()
		assert_lt(_largest_pocket(image), MIN_POCKET, "poche de blanc dans %s : nettoyer_planche.py --trous" % file)


func test_measuring_a_sheet_leaves_it_untouched() -> void:
	var sheet := load(DIR + "kame.webp") as Texture2D
	var before := sheet.get_image().get_size()
	_largest_pocket(sheet.get_image())
	assert_eq(sheet.get_image().get_size(), before, "la planche partagée garde sa taille")
