class_name SkinMetrics
extends RefCounted
## Mesures de la charte des peaux (docs/tech/peaux.md) sur une image rendue : on ne garde que
## les pixels de peau (masque rendu à part), passés en Lab. Logique pure, sans écran.


## Mesures de [param beauty] sur les pixels où [param mask] est blanc (rouge > 0,6) :
## pixels, clarte (L* moyen), chroma (C* moyen), teinte (angle h de la couleur moyenne, en
## degrés), modele (L* du 90e centile moins celui du 10e).
static func measure(beauty: Image, mask: Image) -> Dictionary:
	var lightness: Array[float] = []
	var sum_a := 0.0
	var sum_b := 0.0
	var sum_chroma := 0.0
	var w := mini(beauty.get_width(), mask.get_width())
	var h := mini(beauty.get_height(), mask.get_height())
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			if mask.get_pixel(x, y).r <= 0.6:
				continue
			var lab := to_lab(beauty.get_pixel(x, y))
			lightness.append(lab.x)
			sum_a += lab.y
			sum_b += lab.z
			sum_chroma += Vector2(lab.y, lab.z).length()
	var n := lightness.size()
	if n == 0:
		return {"pixels": 0}
	lightness.sort()
	var total := 0.0
	for l in lightness:
		total += l
	var hue := rad_to_deg(atan2(sum_b / n, sum_a / n))
	return {
		"pixels": n * 4,
		"clarte": total / n,
		"chroma": sum_chroma / n,
		"teinte": fposmod(hue, 360.0),
		"modele": lightness[int(n * 0.9)] - lightness[int(n * 0.1)],
	}


## Écarts de [param metrics] aux [param limits] (section `controle.seuils` de peau.json) ;
## vide si la peau tient la charte.
static func problems(metrics: Dictionary, limits: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if int(metrics.get("pixels", 0)) < int(limits.get("pixels_min", 1)):
		out.append("peau peu visible (%d pixels)" % int(metrics.get("pixels", 0)))
		return out
	var checks := [
		["clarte", "clarte_min", "clarte_max", "peau noyée ou délavée"],
		["chroma", "chroma_min", "", "peau grise"],
		["teinte", "teinte_min", "teinte_max", "teinte qui n'est plus un brun chaud"],
		["modele", "modele_min", "", "peau plate, cireuse"],
	]
	for check: Array in checks:
		var value := float(metrics[check[0]])
		var low := float(limits.get(check[1], -INF))
		var high := float(limits.get(check[2], INF)) if check[2] != "" else INF
		if value < low or value > high:
			out.append("%s (%s = %.1f)" % [check[3], check[0], value])
	return out


## Couleur sRGB [param c] en Lab (D65) : x = L*, y = a*, z = b*.
static func to_lab(c: Color) -> Vector3:
	var lin := Vector3(_linear(c.r), _linear(c.g), _linear(c.b))
	var x := (0.4124 * lin.x + 0.3576 * lin.y + 0.1805 * lin.z) / 0.95047
	var y := 0.2126 * lin.x + 0.7152 * lin.y + 0.0722 * lin.z
	var z := (0.0193 * lin.x + 0.1192 * lin.y + 0.9505 * lin.z) / 1.08883
	var fx := _f(x)
	var fy := _f(y)
	var fz := _f(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))


static func _linear(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


static func _f(t: float) -> float:
	return pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0
