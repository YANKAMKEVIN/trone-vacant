class_name UiSkin
extends RefCounted
## Habillage des panneaux de l'interface (pistes de DA du combat, `data/ui/skins.json`) ; la
## piste « palais » (pièces peintes) est dans UiPalace. Les autres pistes :
## chaque piste peint une fois, en mémoire, une texture « neuf parts » (fond, cadre, bandes) que
## les panneaux étirent ou répètent. « bible » garde les panneaux NUIT à filet LAITON de la
## bible UI/UX. Aucun fichier image : tout vient des couleurs et des réglages en données.

const PATH: String = "res://data/ui/skins.json"
## Côté de la texture peinte et largeur de ses bords (px).
const SIDE: int = 128
const EDGE: int = 32

static var _data: Dictionary = {}
static var _cache: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func skins() -> Array:
	return (data().get("pistes", {}) as Dictionary).keys()


static func spec(id: String) -> Dictionary:
	return (data().get("pistes", {}) as Dictionary).get(id, {})


static func color(id: String, key: String, fallback: Color = Color.MAGENTA) -> Color:
	var raw: Variant = spec(id).get("couleurs", {}).get(key)
	return Color(String(raw)) if raw != null else fallback


## Panneau de la piste [param id] ; [param state] : "normal", "choisi", "ennemi", "eteint".
static func panel(id: String, state: String = "normal") -> StyleBox:
	if String(spec(id).get("style", "")) == "palais":
		return UiPalace.panel(state)
	if String(spec(id).get("style", "")) == "verre":
		return UiGlass.panel(id, state)
	if bool(spec(id).get("plat", false)):
		return _flat(id, state)
	var key := id + "/" + state
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(_paint(id, state))
	var box := StyleBoxTexture.new()
	box.texture = _cache[key]
	box.set_texture_margin_all(EDGE)
	# Répété plutôt qu'étiré : le grain reste fin et les losanges gardent leur forme.
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	var pad := UiTokens.size("espacement")
	box.content_margin_left = pad + 10
	box.content_margin_right = pad + 10
	box.content_margin_top = pad * 0.5 + 8 + float(spec(id).get("bande_hauteur", 0)) * 0.6
	box.content_margin_bottom = pad * 0.5 + 8 + float(spec(id).get("bande_hauteur", 0)) * 0.6
	return box


## Piste plate (esprit Pokemake) : panneau arrondi translucide à filet clair ; sélection dorée
## qui brille.
static func _flat(id: String, state: String) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color(id, "fond")
	box.border_color = color(id, "cadre")
	box.set_border_width_all(2)
	box.set_corner_radius_all(int(spec(id).get("rayon", 16)))
	box.corner_detail = 8
	box.anti_aliasing = true
	box.shadow_color = Color(0, 0, 0, 0.35)
	box.shadow_size = 10
	match state:
		"choisi":
			box.border_color = color(id, "choisi")
			box.set_border_width_all(4)
			box.shadow_color = color(id, "lueur")
			box.shadow_size = 18
		"ennemi":
			box.border_color = color(id, "ennemi")
		"eteint":
			box.bg_color = Color(box.bg_color, box.bg_color.a * 0.6)
	var pad := UiTokens.size("espacement")
	box.content_margin_left = pad + 6
	box.content_margin_right = pad + 6
	box.content_margin_top = pad * 0.5 + 4
	box.content_margin_bottom = pad * 0.5 + 4
	return box


## Couleur propre d'une grande action (FRAPPER, TECHNIQUES…) dans la piste, ou transparent.
static func command_color(id: String, command: String) -> Color:
	var raw: Variant = (spec(id).get("commandes", {}) as Dictionary).get(command)
	return Color(String(raw)) if raw != null else Color.TRANSPARENT


## Bouton plein d'une couleur (grande action, carte de technique) : fond [param tint] et filet
## plus clair ; appuyé ou choisi, filet doré et lueur.
static func filled(id: String, tint: Color, state: String = "normal") -> StyleBox:
	if String(spec(id).get("style", "")) == "palais":
		return UiPalace.pill(state)
	if String(spec(id).get("style", "")) == "verre":
		return UiGlass.panel(id, state, tint)
	var box := _flat(id, "normal")
	box.bg_color = Color(tint, 0.92)
	box.border_color = tint.lightened(0.35)
	if state == "choisi":
		box.border_color = color(id, "choisi")
		box.set_border_width_all(4)
		box.shadow_color = color(id, "lueur")
		box.shadow_size = 18
	elif state == "eteint":
		box.bg_color = Color(tint.darkened(0.55), 0.85)
		box.border_color = Color(1, 1, 1, 0.12)
	return box


## Médaillon rond de la piste (file des tours, DÉFENDRE) : fond, anneau épais, filet intérieur.
static func medallion(id: String, side: float, state: String = "normal") -> StyleBox:
	if String(spec(id).get("style", "")) == "palais":
		return UiPalace.medallion(state)
	var box := StyleBoxFlat.new()
	box.bg_color = color(id, "medaillon_fond")
	var ring := "anneau"
	if state == "choisi":
		ring = "choisi"
	elif state == "ennemi":
		ring = "ennemi"
	box.border_color = color(id, ring)
	box.set_border_width_all(int(spec(id).get("anneau_largeur", 5)) + (2 if state == "choisi" else 0))
	box.set_corner_radius_all(int(side / 2.0))
	box.corner_detail = 16
	box.anti_aliasing = true
	box.shadow_color = color(id, "lueur") if state == "choisi" else Color(0, 0, 0, 0.5)
	box.shadow_size = 14 if state == "choisi" else 6
	return box


static func _paint(id: String, state: String) -> Image:
	var s := spec(id)
	var img := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var base := color(id, "fond")
	var grain := float(s.get("grain", 0.04))
	var threads := String(s.get("texture", "")) == "tisse"
	var inset := 6
	var cut := int(s.get("coin", 10))
	for y in SIDE:
		for x in SIDE:
			if _outside(x, y, inset, cut):
				continue
			var c := base
			var n := rng.randf_range(-grain, grain)
			if threads:
				n += (0.035 if x % 3 == 0 else 0.0) - (0.02 if y % 4 == 0 else 0.0)
			img.set_pixel(x, y, Color(c.r + n, c.g + n, c.b + n, c.a))
	var frame := color(id, "cadre")
	var inner := color(id, "filet", frame.darkened(0.25))
	if state == "choisi":
		frame = color(id, "choisi")
		inner = frame
		_glow(img, color(id, "lueur"), inset, cut)
	elif state == "ennemi":
		frame = color(id, "ennemi")
	elif state == "eteint":
		frame = frame.darkened(0.5)
		inner = inner.darkened(0.5)
	_frame(img, frame, inset, cut, int(s.get("cadre_largeur", 3)))
	if bool(s.get("double_cadre", false)):
		_frame(img, inner, inset + int(s.get("cadre_largeur", 3)) + 4, maxi(0, cut - 4), 1)
	if String(s.get("bande", "")) == "losanges":
		var h := int(s.get("bande_hauteur", 20))
		_band(img, inset + 3, h, id)
		_band(img, SIDE - inset - 3 - h, h, id)
	return img


static func _outside(x: int, y: int, inset: int, cut: int) -> bool:
	if x < inset or y < inset or x >= SIDE - inset or y >= SIDE - inset:
		return true
	var dx := mini(x - inset, SIDE - 1 - inset - x)
	var dy := mini(y - inset, SIDE - 1 - inset - y)
	return dx + dy < cut


static func _frame(img: Image, c: Color, inset: int, cut: int, width: int) -> void:
	for y in SIDE:
		for x in SIDE:
			if _outside(x, y, inset, cut):
				continue
			if _outside(x, y, inset + width, maxi(0, cut - width / 2)):
				img.set_pixel(x, y, c)


static func _glow(img: Image, c: Color, inset: int, cut: int) -> void:
	for y in SIDE:
		for x in SIDE:
			if not _outside(x, y, inset, cut):
				continue
			for d in inset:
				if not _outside(x, y, inset - d - 1, cut):
					img.set_pixel(x, y, Color(c, c.a * (1.0 - float(d) / inset)))
					break


## Bande de losanges or et turquoise sur fond sombre (période 32 px : elle se répète sans
## couture quand le panneau s'élargit).
static func _band(img: Image, top: int, h: int, id: String) -> void:
	var dark := color(id, "bande_fond")
	var gold := color(id, "cadre")
	var tq := color(id, "losange")
	for y in range(top, top + h):
		for x in range(6, SIDE - 6):
			if _outside(x, y, 6, int(spec(id).get("coin", 10))):
				continue
			var cx := (x % 16) - 8
			var cy := y - top - h / 2
			var inside := absi(cx) + absi(cy) <= h / 2 - 3
			var col := dark
			if inside:
				col = tq if (x / 16) % 2 == 0 else gold
			elif y == top or y == top + h - 1:
				col = gold
			img.set_pixel(x, y, col)
