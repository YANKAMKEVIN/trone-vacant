extends GutTest
## Mesures de la charte des peaux ([SkinMetrics]) : une peau grise, noyée, délavée ou plate
## est refusée ; un brun chaud modelé passe (docs/tech/peaux.md).

const LIMITS := {"clarte_min": 16.0, "clarte_max": 56.0, "chroma_min": 10.0, "teinte_min": 18.0,
	"teinte_max": 78.0, "modele_min": 7.0, "pixels_min": 100}


## Image 40 × 40 : moitié gauche [param a], moitié droite [param b] (le modelé).
func _skin(a: Color, b: Color) -> Image:
	var image := Image.create(40, 40, false, Image.FORMAT_RGB8)
	image.fill_rect(Rect2i(0, 0, 20, 40), a)
	image.fill_rect(Rect2i(20, 0, 20, 40), b)
	return image


func _mask(on: bool = true) -> Image:
	var image := Image.create(40, 40, false, Image.FORMAT_RGB8)
	image.fill(Color.WHITE if on else Color.BLACK)
	return image


func test_lab_of_white_and_black() -> void:
	var white := SkinMetrics.to_lab(Color.WHITE)
	assert_almost_eq(white.x, 100.0, 0.5)
	assert_almost_eq(white.y, 0.0, 0.5)
	assert_almost_eq(SkinMetrics.to_lab(Color.BLACK).x, 0.0, 0.5)


func test_warm_modelled_brown_passes() -> void:
	var metrics := SkinMetrics.measure(_skin(Color("6b3a24"), Color("3e2015")), _mask())
	assert_eq(SkinMetrics.problems(metrics, LIMITS), [] as Array[String])
	assert_between(float(metrics.teinte), 18.0, 78.0)


func test_grey_skin_is_refused() -> void:
	var metrics := SkinMetrics.measure(_skin(Color("5a5a5c"), Color("3a3a3c")), _mask())
	var issues := SkinMetrics.problems(metrics, LIMITS)
	assert_true(issues.any(func(s: String) -> bool: return s.begins_with("peau grise")), str(issues))


func test_crushed_skin_is_refused() -> void:
	var metrics := SkinMetrics.measure(_skin(Color("1c0e09"), Color("140a06")), _mask())
	var issues := SkinMetrics.problems(metrics, LIMITS)
	assert_true(issues.any(func(s: String) -> bool: return s.begins_with("peau noyée")), str(issues))


func test_flat_waxy_skin_is_refused() -> void:
	var metrics := SkinMetrics.measure(_skin(Color("6b3a24"), Color("6b3a24")), _mask())
	var issues := SkinMetrics.problems(metrics, LIMITS)
	assert_true(issues.any(func(s: String) -> bool: return s.begins_with("peau plate")), str(issues))


func test_purple_cast_is_refused() -> void:
	var metrics := SkinMetrics.measure(_skin(Color("5a3a6e"), Color("3a2048")), _mask())
	var issues := SkinMetrics.problems(metrics, LIMITS)
	assert_true(issues.any(func(s: String) -> bool: return s.begins_with("teinte")), str(issues))


func test_no_skin_visible_is_reported() -> void:
	var metrics := SkinMetrics.measure(_skin(Color("6b3a24"), Color("3e2015")), _mask(false))
	assert_eq(int(metrics.pixels), 0)
	assert_eq(SkinMetrics.problems(metrics, LIMITS).size(), 1)
