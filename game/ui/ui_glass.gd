class_name UiGlass
extends RefCounted
## Piste « verre royal » (afrofuturisme du palais) : panneau de verre sombre aux angles taillés
## (deux grands, deux petits), filet d'or, réseau de losanges du palais gravé en lumière très
## douce, et une **veine lumineuse** au bord gauche, de la couleur de l'action (turquoise par
## défaut). Peint une fois en mémoire (texture « neuf parts » répétée, sans couture).

const SIDE: int = 128
const EDGE: int = 32
const INSET: int = 6

static var _cache: Dictionary = {}


## Panneau de verre de la piste [param id]. [param accent] : couleur de la veine (transparent =
## celle de la piste) ; [param state] : normal, choisi, ennemi, eteint.
static func panel(id: String, state: String = "normal", accent: Color = Color.TRANSPARENT) -> StyleBoxTexture:
	if accent.a <= 0.0:
		accent = UiSkin.color(id, "veine")
	if state == "ennemi":
		accent = UiSkin.color(id, "ennemi")
	var key := "%s/%s/%s" % [id, state, accent.to_html()]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(_paint(id, state, accent))
	var box := StyleBoxTexture.new()
	box.texture = _cache[key]
	box.set_texture_margin_all(EDGE)
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	var pad := UiTokens.size("espacement")
	box.content_margin_left = pad + 14
	box.content_margin_right = pad + 8
	box.content_margin_top = pad * 0.5 + 8
	box.content_margin_bottom = pad * 0.5 + 8
	return box


static func _paint(id: String, state: String, accent: Color) -> Image:
	var s := UiSkin.spec(id)
	var big := int(s.get("coin", 16))
	var small := int(s.get("petit_coin", 4))
	var img := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	var glass := UiSkin.color(id, "fond")
	var gold := UiSkin.color(id, "cadre")
	var etch := Color(gold, float(s.get("gravure", 0.06)))
	var dim := 0.45 if state == "eteint" else 1.0
	for y in SIDE:
		for x in SIDE:
			if _outside(x, y, INSET, big, small):
				continue
			var c := glass
			if (x + y) % 16 == 0 or (x - y + SIDE) % 16 == 0:
				c = c.blend(etch)
			img.set_pixel(x, y, c)
	var frame := gold
	if state == "choisi":
		frame = accent.lightened(0.2)
		_halo(img, Color(accent, 0.55), big, small)
	_ring(img, Color(frame, frame.a * dim), INSET, big, small, 2)
	_ring(img, Color(gold, 0.22 * dim), INSET + 5, maxi(0, big - 3), maxi(0, small - 2), 1)
	# Veine lumineuse au bord gauche (répétée en hauteur) et son reflet dans le verre.
	for y in SIDE:
		for x in range(INSET + 3, INSET + 22):
			if _outside(x, y, INSET + 2, big, small):
				continue
			var d := x - (INSET + 3)
			var a := 1.0 if d < 4 else 0.35 * (1.0 - float(d - 4) / 15.0)
			img.set_pixel(x, y, img.get_pixel(x, y).blend(Color(accent, a * dim)))
	# Trait de circuit le long du grand angle haut gauche.
	for i in range(big + 2, EDGE - INSET):
		for t in 2:
			img.set_pixel(INSET + i, INSET + 3 + t, Color(accent, 0.9 * dim))
	return img


static func _outside(x: int, y: int, inset: int, big: int, small: int) -> bool:
	if x < inset or y < inset or x >= SIDE - inset or y >= SIDE - inset:
		return true
	var l := x - inset
	var r := SIDE - 1 - inset - x
	var t := y - inset
	var b := SIDE - 1 - inset - y
	if l + t < big or r + b < big:
		return true
	return r + t < small or l + b < small


static func _ring(img: Image, c: Color, inset: int, big: int, small: int, width: int) -> void:
	for y in SIDE:
		for x in SIDE:
			if not _outside(x, y, inset, big, small) and _outside(x, y, inset + width,
					maxi(0, big - width), maxi(0, small - width)):
				img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


static func _halo(img: Image, c: Color, big: int, small: int) -> void:
	for y in SIDE:
		for x in SIDE:
			if not _outside(x, y, INSET, big, small):
				continue
			for d in INSET:
				if not _outside(x, y, INSET - d - 1, big, small):
					img.set_pixel(x, y, Color(c, c.a * (1.0 - float(d) / INSET)))
					break
