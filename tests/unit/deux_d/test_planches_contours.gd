extends GutTest
## Retour de Kevin (14/12) : « certains personnages semblent avoir des contours blancs », et
## « ça doit être vérifié avant la livraison ». Les planches sont peintes sur fond clair puis
## détourées : une découpe lâche laisse un liseré pâle, très visible de nuit. Ce test mesure, pour
## chaque planche, la part du bord du corps qui est presque blanche, et bloque la régression
## (garde_lance était à 36 % après un repeint sans nettoyage). Nettoyage : tools/assets/nettoyer_planche.py.

const DIR := "res://assets/deux_d/figures/"
const DEFAULT_CEILING := 0.02
## Matières claires par nature (écharpe crème, pagne blanc, pelage gris clair) : plafond propre à
## la planche, un peu au-dessus du taux actuel, pour que le défaut ne revienne pas.
const CEILINGS := {
	"fatou_couteau": 0.085, "koffi": 0.06, "ndoumbe": 0.05, "loup_gris": 0.13,
	"leopard_brumes": 0.04, "leopard_brumes_combat": 0.07, "loup_gris_combat": 0.06,
}


func _fringe_rate(image: Image) -> float:
	image.convert(Image.FORMAT_RGBA8)
	var w := image.get_width()
	var h := image.get_height()
	var edge := 0
	var light := 0
	for y in range(h):
		for x in range(w):
			var c := image.get_pixel(x, y)
			if c.a < 100.0 / 255.0:
				continue
			if not _near_clear(image, x, y, w, h):
				continue
			edge += 1
			if c.r > 165.0 / 255.0 and c.g > 165.0 / 255.0 and c.b > 165.0 / 255.0:
				light += 1
	return float(light) / maxf(float(edge), 1.0)


func _near_clear(image: Image, x: int, y: int, w: int, h: int) -> bool:
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var nx := x + dx
			var ny := y + dy
			if nx < 0 or ny < 0 or nx >= w or ny >= h:
				continue
			if image.get_pixel(nx, ny).a < 30.0 / 255.0:
				return true
	return false


func test_no_sheet_has_a_white_fringe() -> void:
	var dir := DirAccess.open(DIR)
	var names: Array[String] = []
	for f in dir.get_files():
		if f.ends_with(".webp"):
			names.append(f.get_basename())
	assert_gt(names.size(), 15, "planches trouvées")
	for n in names:
		var image := (load(DIR + n + ".webp") as Texture2D).get_image()
		if image.is_compressed():
			image.decompress()
		var rate := _fringe_rate(image)
		var ceiling := float(CEILINGS.get(n, DEFAULT_CEILING))
		assert_lt(rate, ceiling, "liseré clair sur %s : %.1f %% du bord (max %.1f %%), à passer à nettoyer_planche.py --trous" % [n, rate * 100.0, ceiling * 100.0])
