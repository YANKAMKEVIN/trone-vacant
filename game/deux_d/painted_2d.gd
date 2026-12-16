class_name Painted2D
extends RefCounted
## Petites choses des corps peints du combat 2D : hauteur réellement peinte et ombre au sol.

static var _tops: Dictionary = {}
static var _shadow: Texture2D


## Hauteur (m) du haut du dessin au-dessus des pieds, au repos (garde, ou arrêt de la marche) :
## un geste (arme levée) ne fait pas sauter la plaque du nom.
static func top_height(sprite: Sprite3D) -> float:
	var frame := rest_frame(sprite)
	var cell := Vector2i(sprite.texture.get_size()) / Vector2i(sprite.hframes, sprite.vframes)
	var key := "%d:%d" % [sprite.texture.get_rid().get_id(), frame]
	if not _tops.has(key):
		var image := sprite.texture.get_image()
		# Certaines textures ont leurs dimensions avant de permettre une lecture CPU.
		# Garder la cellule entière sans mémoriser ce repli : l'alpha pourra arriver ensuite.
		if image == null or image.is_empty():
			return (sprite.offset.y + cell.y / 2.0) * sprite.pixel_size
		if image.is_compressed() and image.decompress() != OK:
			return (sprite.offset.y + cell.y / 2.0) * sprite.pixel_size
		var at := Vector2i(frame % sprite.hframes, frame / sprite.hframes) * cell
		_tops[key] = image.get_region(Rect2i(at, cell)).get_used_rect().position.y
	return (sprite.offset.y + cell.y / 2.0 - float(_tops[key])) * sprite.pixel_size


static func rest_frame(sprite: Sprite3D) -> int:
	var row := sprite.frame / sprite.hframes
	var sheet: Dictionary = sprite.get_meta("planche_combat", {})
	if not sheet.is_empty():
		var gestures: Dictionary = sheet.get("gestes", {})
		var lines := CombatPoses2D.lines(sheet)
		return row / lines * lines * sprite.hframes + int(gestures.get("garde", 0))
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
