class_name BattleFloatAnchor
extends RefCounted
## Une référence au corps réellement posé : aucun décalage depuis la hauteur nominale.


static func sample(stage: BattleStage, uid: String) -> Dictionary:
	var figure := stage.figure(uid)
	if figure == null or stage.camera == null:
		return {}
	var skeleton := BattleEquipment.skeleton_of(figure)
	if skeleton != null:
		for bone in ["Spine2", "Spine1", "Neck"]:
			var index := DialoguePose.bone_of(skeleton, bone)
			if index < 0:
				continue
			var point := stage.camera.unproject_position(skeleton.to_global(skeleton.get_bone_global_pose(index).origin))
			var rect := Rect2(point, Vector2.ZERO)
			for part in ["Head", "Hips", "LeftArm", "RightArm"]:
				var id := DialoguePose.bone_of(skeleton, part)
				if id >= 0:
					rect = rect.expand(stage.camera.unproject_position(skeleton.to_global(skeleton.get_bone_global_pose(id).origin)))
			return {"point": point, "rect": rect}
	# Bêtes et volumes sans squelette humain : les vrais maillages du modèle, sans son arme.
	var root: Node = figure
	for child in figure.get_children():
		if child is CharacterModel or child is KameModel:
			root = child
			break
	var points: Array[Vector2] = []
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or not mesh.is_visible_in_tree():
			continue
		var bounds := mesh.get_aabb()
		for corner in 8:
			points.append(stage.camera.unproject_position(mesh.to_global(bounds.get_endpoint(corner))))
	if points.is_empty():
		return {}
	var rect := Rect2(points[0], Vector2.ZERO)
	for point in points:
		rect = rect.expand(point)
	return {"point": rect.get_center(), "rect": rect}


static func preferred(sample_: Dictionary, extent: Vector2, side: int) -> Vector2:
	var rect: Rect2 = sample_.rect
	var point: Vector2 = sample_.point
	var margin := UiTokens.size("combat_flottant_corps_ecart")
	return Vector2(rect.end.x + margin if side > 0 else rect.position.x - extent.x - margin,
		point.y - extent.y * 0.5)
