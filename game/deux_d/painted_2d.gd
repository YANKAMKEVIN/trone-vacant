class_name Painted2D
extends RefCounted
## Petites choses des corps peints du combat 2D : hauteur réellement peinte et ombre au sol.

static var _tops: Dictionary = {}
static var _shadow: Texture2D
static var _bounds: Dictionary = {}


## Rectangle visible du geste courant, arme comprise ; le vide de l'atlas ne réserve pas d'espace.
static func screen_rect(sprite: Sprite3D, camera: Camera3D) -> Rect2:
	var cell := Vector2i(sprite.texture.get_size()) / Vector2i(sprite.hframes, sprite.vframes)
	var key := "%d:%d:%d:%d" % [sprite.texture.get_rid().get_id(), sprite.hframes, sprite.vframes, sprite.frame]
	var used := Rect2i(Vector2i.ZERO, cell)
	if _bounds.has(key):
		used = _bounds[key]
	else:
		var image := sprite.texture.get_image()
		if image != null and not image.is_empty() and (not image.is_compressed() or image.decompress() == OK):
			var coords := Vector2i(sprite.frame % sprite.hframes, sprite.frame / sprite.hframes)
			used = image.get_region(Rect2i(coords * cell, cell)).get_used_rect()
			_bounds[key] = used
	var points: Array[Vector2] = []
	for pixel: Vector2 in [Vector2(used.position), Vector2(used.end)]:
		var delta := Vector2(pixel.x - cell.x * 0.5 + sprite.offset.x,
			cell.y * 0.5 - pixel.y + sprite.offset.y) * sprite.pixel_size
		points.append(camera.unproject_position(sprite.global_position
			+ camera.global_basis.x * delta.x + camera.global_basis.y * delta.y))
	return Rect2(points[0], points[1] - points[0]).abs()


## Hauteur (m) du haut du dessin au-dessus des pieds, au repos (garde, ou arrêt de la marche) :
## un geste (arme levée) ne fait pas sauter la plaque du nom.
static func top_height(sprite: Sprite3D) -> float:
	var frame := rest_frame(sprite)
	var texture := sprite.texture
	var columns := sprite.hframes
	var rows := sprite.vframes
	var offset_y := sprite.offset.y
	var sheet: Dictionary = sprite.get_meta("planche_combat", {})
	if not sheet.is_empty():
		texture = load(str(sheet.planche)) as Texture2D
		columns = int(sheet.get("colonnes", 6))
		rows = 2 * CombatPoses2D.lines(sheet)
	var cell := Vector2i(texture.get_size()) / Vector2i(columns, rows)
	if not SpearReference2D.profile(sprite).is_empty():
		offset_y = SpearReference2D.point(sprite, "appui", "garde").y - cell.y * 0.5
	var key := "%d:%d" % [texture.get_rid().get_id(), frame]
	if not _tops.has(key):
		var image := texture.get_image()
		# Certaines textures ont leurs dimensions avant de permettre une lecture CPU.
		# Garder la cellule entière sans mémoriser ce repli : l'alpha pourra arriver ensuite.
		if image == null or image.is_empty():
			return (offset_y + cell.y / 2.0) * sprite.pixel_size
		if image.is_compressed() and image.decompress() != OK:
			return (offset_y + cell.y / 2.0) * sprite.pixel_size
		var at := Vector2i(frame % columns, frame / columns) * cell
		_tops[key] = image.get_region(Rect2i(at, cell)).get_used_rect().position.y
	return (offset_y + cell.y / 2.0 - float(_tops[key])) * sprite.pixel_size


static func rest_frame(sprite: Sprite3D) -> int:
	var row := sprite.frame / sprite.hframes
	var sheet: Dictionary = sprite.get_meta("planche_combat", {})
	if not sheet.is_empty():
		var gestures: Dictionary = sheet.get("gestes", {})
		var lines := CombatPoses2D.lines(sheet)
		var side := int(CombatPoses2D.ROWS.get(str(sprite.get_meta("rangee_combat", "droite")), 0))
		return side * lines * int(sheet.get("colonnes", 6)) + int(gestures.get("garde", 0))
	if not sprite.has_meta("figure"):
		return sprite.frame
	var who := str(sprite.get_meta("figure"))
	return row * sprite.hframes + Figure2D.rest_column(who, str(Figure2D.ROWS.find_key(row)))


## Ombre ronde et douce posée sous un corps.
static func shadow_mesh(size: Vector2) -> MeshInstance3D:
	if _shadow == null:
		var gradient := Gradient.new()
		gradient.set_color(0, Color(0, 0, 0, 0.55))
		gradient.set_color(1, Color(0, 0, 0, 0.0))
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		_shadow = tex
	var quad := QuadMesh.new()
	quad.size = size
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = _shadow
	var mesh := MeshInstance3D.new()
	mesh.name = "Ombre"
	mesh.mesh = quad
	mesh.material_override = mat
	mesh.rotation_degrees = Vector3(-90, 0, 0)
	mesh.position.y = 0.01
	return mesh
