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
	"fatou_couteau": 0.085, "koffi": 0.06, "nale": 0.05, "mariam": 0.05, "ndoumbe": 0.05, "loup_gris": 0.13,
	"sekou": 0.032,  # ses cheveux blancs (2,4 %) ; le corps seul est à 0,35 %
	"leopard_brumes": 0.04, "leopard_brumes_combat": 0.07, "loup_gris_combat": 0.06,
	"mere_aya": 0.22, "sika": 0.03,
	"alma_adulte": 0.16,  # robe blanche des Veilleuses (14,4 %) ; le liseré autour de la peau et des cheveux est à 0,44 %
	"chien_sauvage": 0.05, "chien_sauvage_combat": 0.04,  # pattes et poitrail crème (4,0 et 2,9 %) ; halo réel 0,65 et 0,48 %
	"alma_adulte_baton": 0.09,
	"lycaon": 0.04, "lycaon_combat": 0.045,  # bout de queue blanc et pelage clair (3,0 et 3,4 %)
	"treuil": 0.03, "treuil_combat": 0.03,  # bois clair, chaîne et ferrures claires (2,0 et 2,1 %)
	"tamo_baton": 0.06, "ngambi_sabre": 0.04, "tano": 0.05,  # manteau de laine crème (5,0 %), linge crème (3,0 et 4,0 %)
	"tiemoko": 0.04,  # calotte et barbe blanches (3,5 %) ; halo réel nul
	"veilleuse": 0.03,  # ceinture d'argent (2,2 %) ; halo réel nul
	"issa": 0.045,  # tunique de lin crème (4,0 %) ; halo réel nul
	"tamo": 0.04,  # manteau de laine crème (3,0 %)
	"mvondo": 0.04,  # cheveux et barbe blancs (3,0 %)
	"ahou": 0.09,  # robe blanche des Veilleuses (7,7 %) ; halo réel 0,06 %  # même robe au combat (7,6 %) ; halo réel 0,28 %
	"ahou_baton": 0.09,
	"hyene": 0.07, "hyene_combat": 0.07,  # queue et poitrail crème (5,3 %) ; halo réel 0,3 %
	"grand_calao": 0.05, "grand_calao_combat": 0.24,  # rémiges blanches réelles ; halo réel ≤ 0,4 % (pose debout)
	"heron_epreuve": 0.38, "heron_epreuve_combat": 0.32,  # oiseau blanc : bord du corps clair, pas de halo (relu à l'œil)
	"silure": 0.04,  # ventre pâle au bord ; halo réel 0,1 %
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


## Contrôle avant livraison du 14/12 : le nettoyage avait mangé les cheveux blancs du roi au-dessus de
## sa couronne (le fond clair et le cheveu clair se confondent). On compte les pixels pleins dans le
## haut du corps (12 % de la hauteur) : sous ces minimums, la tête est entaillée.
const NDOUMBE_HEAD_MIN := [9100, 10800, 11050, 8850]


func test_cleaning_does_not_eat_the_kings_white_hair() -> void:
	var image := (load(DIR + "ndoumbe.webp") as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	var cell_h := image.get_height() / 4
	for row in range(4):
		var top := -1
		var bottom := -1
		for y in range(cell_h):
			for x in range(image.get_width()):
				if image.get_pixel(x, row * cell_h + y).a > 100.0 / 255.0:
					if top < 0:
						top = y
					bottom = y
					break
		var band := int((bottom - top) * 0.12)
		var solid := 0
		for y in range(top, top + band):
			for x in range(image.get_width()):
				if image.get_pixel(x, row * cell_h + y).a > 100.0 / 255.0:
					solid += 1
		assert_gte(solid, int(NDOUMBE_HEAD_MIN[row]), "tête du roi entaillée (rangée %d)" % row)
