class_name PaintedShadow2D
extends RefCounted
## Ombre peinte couchée au sol ; suit aussi le repère du pied lors d'un changement de pose.


static func create(stage: BattleStage2D, body: Sprite3D, root_yaw: float) -> Sprite3D:
	var shade := Sprite3D.new()
	shade.name = "OmbrePortee"
	shade.texture = body.texture
	shade.hframes = body.hframes
	shade.vframes = body.vframes
	shade.frame = body.frame
	shade.pixel_size = body.pixel_size
	shade.offset = body.offset
	shade.shaded = false
	shade.no_depth_test = false
	shade.texture_filter = body.texture_filter
	shade.modulate = Color(0.05, 0.03, 0.06, float(stage.cast_shadow.get("opacite", 0.5)))
	var to: Array = stage.cast_shadow.get("vers", [-0.6, 0.8])
	var dir := Vector2(float(to[0]), float(to[1])).normalized()
	# Couchée en biais, pas tournée : la ligne des pieds reste dans le plan du corps (axe x de
	# l'écran), chaque pied garde son ombre sous lui ; le haut de l'image file vers [dir].
	var along := Vector3(dir.x, 0.0, dir.y) * float(stage.cast_shadow.get("longueur", 0.6))
	shade.basis = Basis(Vector3.UP, root_yaw).inverse() * Basis(Vector3.RIGHT, along, Vector3.DOWN)
	shade.position.y = 0.012
	body.frame_changed.connect(func() -> void:
		shade.frame = body.frame
		shade.offset = body.offset
		shade.pixel_size = body.pixel_size)
	body.texture_changed.connect(func() -> void:
		shade.texture = body.texture
		shade.hframes = body.hframes
		shade.vframes = body.vframes
		shade.pixel_size = body.pixel_size
		shade.offset = body.offset)
	return shade
