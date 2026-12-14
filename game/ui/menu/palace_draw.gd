class_name PalaceDraw
extends RefCounted
## Pièces peintes du palais (maquette 3 validée, [UiPalace]) dessinées dans un `_draw()` : disque
## de médaillon (au repos, allumé, éteint), plaque, rail d'ornement. Les écrans des menus passent
## par ici pour garder un seul endroit qui sait poser ces pièces hors des StyleBox.

## Disque du médaillon centré sur [param c], de rayon [param r] (bord extérieur de l'anneau),
## tourné de [param spin]. [param lit] (0 → 1) fond l'anneau turquoise par-dessus ; [param open]
## faux = éteint et grisé. Rend faux si la pièce manque (l'appelant dessine alors l'ancien disque).
static func disc(ci: CanvasItem, c: Vector2, r: float, spin: float = 0.0, lit: float = 0.0,
		open: bool = true, piece: String = "medaillon") -> bool:
	var tex := UiPalace.texture(piece)
	if tex == null:
		return false
	var tint := Color.WHITE if open else Color(0.42, 0.4, 0.4, 0.9)
	ci.draw_circle(c + Vector2(0, r * 0.08), r * 0.98, Color(0, 0, 0, 0.42))
	ci.draw_set_transform(c, spin, Vector2.ONE)
	var side := r * 2.0
	ci.draw_texture_rect(tex, Rect2(Vector2(-side, -side) / 2.0, Vector2(side, side)), false, tint)
	var active := UiPalace.texture("medaillon_actif")
	if lit > 0.0 and active != null:
		# La pièce allumée a un halo autour de l'anneau : un peu plus grande pour que les anneaux coïncident.
		var k := float(active.get_width()) / float(tex.get_width())
		var big := side * k
		ci.draw_texture_rect(active, Rect2(Vector2(-big, -big) / 2.0, Vector2(big, big)), false, Color(1, 1, 1, lit))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true


## Plaque du palais (neuf parts) sur [param rect] ; allumée si [param chosen].
static func plate(ci: CanvasItem, rect: Rect2, chosen: bool = false) -> void:
	ci.draw_style_box(UiStyle.selected() if chosen else UiStyle.panel(), rect)


## Rail d'ornement (filet de bronze à veines turquoise) centré sur [param c], large de [param w].
static func rail(ci: CanvasItem, c: Vector2, w: float) -> bool:
	var tex := UiPalace.texture("rail")
	if tex == null:
		return false
	var h := w * float(tex.get_height()) / float(tex.get_width())
	ci.draw_texture_rect(tex, Rect2(c - Vector2(w, h) / 2.0, Vector2(w, h)), false)
	return true


## Nœud du rail (sous un titre de section), [param w] de large.
static func rail_node(w: float) -> Control:
	var node := Control.new()
	node.name = "Rail"
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := UiPalace.texture("rail")
	var h := w * (float(tex.get_height()) / float(tex.get_width()) if tex != null else 0.1)
	node.custom_minimum_size = Vector2(w, h)
	node.draw.connect(func() -> void: rail(node, node.size / 2.0, minf(w, node.size.x)))
	return node


## Rail étiré sur toute la largeur (filet sous un titre de section) : bouts gravés gardés.
static func rail_strip(height: float = 22.0) -> NinePatchRect:
	var strip := NinePatchRect.new()
	strip.name = "Rail"
	strip.texture = UiPalace.texture("rail")
	strip.patch_margin_left = 40
	strip.patch_margin_right = 40
	strip.custom_minimum_size = Vector2(0, height)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return strip


## Pastille du curseur : le socle de bronze du bouton peint, à [param side] px.
static func knob(side: int = 60) -> Texture2D:
	var tex := UiPalace.texture("socle")
	if tex == null:
		return null
	var image := tex.get_image().duplicate() as Image
	if image.is_compressed():
		image.decompress()
	image.resize(side, side, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(image)
