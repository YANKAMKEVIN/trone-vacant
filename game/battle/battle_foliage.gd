class_name BattleFoliage
extends Node
## Dégage les corps des herbes qui traversent les plans de combat. Seuls les modèles
## végétaux bas s'inclinent en hauteur ; collisions, cachettes et troncs restent en place.
## Le lieu retrouve exactement ses plantes à la sortie du combat.

var grasses: Array[Dictionary] = []


static func attach(stage: BattleStage, battle: Battle) -> BattleFoliage:
	if stage is BattleStage2D: return null
	var owner := stage.get_parent()
	var room: Node
	while owner != null:
		room = owner.get_node_or_null("Salle")
		if room != null: break
		owner = owner.get_parent()
	if room == null: return null
	var node := BattleFoliage.new()
	node.name = "HerbesDuPremierPlan"
	var bodies: Array[Dictionary] = []
	var frames: Array[Transform3D] = [stage.camera.transform]
	var planner := BattleCamera.new(stage.camera, BattleStaging.shared())
	for fighter in battle.fighters:
		if not fighter.active: continue
		var body := stage._body(fighter.uid)
		bodies.append(body)
		frames.append(stage.turn_frame(fighter.uid, battle))
		for shot: Variant in BattleStaging.shared().data.get("cameras", {}).values():
			if shot is Dictionary and not shot.is_empty():
				frames.append(planner.frame(shot, body.pieds))
	node._grass(stage, room, frames, bodies)
	if node.grasses.is_empty():
		node.free()
		return null
	stage.add_child(node)
	if stage.reduced_motion:
		node._bend(1.0)
	else:
		node.create_tween().tween_method(node._bend, 0.0, 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	return node


func _grass(stage: BattleStage, room: Node, frames: Array[Transform3D], bodies: Array[Dictionary]) -> void:
	for node: MultiMeshInstance3D in room.find_children("*", "MultiMeshInstance3D", true, false):
		var multi := node.multimesh
		if not node.is_visible_in_tree() or multi == null or multi.mesh == null: continue
		var material := multi.mesh.surface_get_material(0) as ShaderMaterial
		if material == null or material.shader.resource_path != TrailDressing.GRASS_SHADER: continue
		var positions: Array = node.get_meta("positions_herbes", [])
		for i in mini(multi.instance_count, positions.size()):
			var rest: Transform3D = positions[i]
			var world := node.global_transform * rest
			if absf(world.basis.determinant()) < 0.000001: continue
			if world.origin.distance_to(stage.global_position) > 18.0: continue
			if _box_blocks(stage, multi.mesh.get_aabb(), world, frames, bodies):
				grasses.append({"multi": multi, "index": i, "rest": rest})


static func _box_blocks(stage: BattleStage, box: AABB, world: Transform3D, frames: Array[Transform3D], bodies: Array[Dictionary]) -> bool:
	var inverse := world.affine_inverse()
	for frame in frames:
		var eye := inverse * stage.to_global(frame.origin)
		for body in bodies:
			for part: float in [0.35, 0.65, 0.95]:
				var at := stage.to_global((body.pieds as Vector3) + Vector3.UP * float(body.taille) * part)
				if box.intersects_segment(eye, inverse * at) != null: return true
	return false


func _bend(weight: float) -> void:
	for grass in grasses:
		if int(grass.index) >= (grass.multi as MultiMesh).instance_count: continue
		var rest: Transform3D = grass.rest
		var posed := bent(rest, weight)
		(grass.multi as MultiMesh).set_instance_transform(int(grass.index), posed)


func _exit_tree() -> void:
	for grass in grasses:
		if int(grass.index) >= (grass.multi as MultiMesh).instance_count: continue
		(grass.multi as MultiMesh).set_instance_transform(int(grass.index), grass.rest)


static func bent(rest: Transform3D, weight: float) -> Transform3D:
	return Transform3D(rest.basis.scaled(Vector3(1, lerpf(1.0, 0.28, weight), 1)), rest.origin)
