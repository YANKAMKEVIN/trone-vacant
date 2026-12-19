class_name BattleEmission
extends RefCounted
## Le projectile quitte le vrai corps (main ou regard), dans le repère du terrain.


static func origin(d: BattleDirector, uid: String) -> Vector3:
	var f := d.stage.figure(uid)
	if f == null:
		return d._chest(uid)
	if SpearProjection3D.applies(d, uid, d._motion_id):
		return SpearProjection3D.tip(d, uid)
	if d.stage is BattleStage2D and (d.stage as BattleStage2D).has_flame(uid):
		return (d.stage as BattleStage2D).flame_point(uid)
	var actor := d.battle.find(uid)
	var spec := BattleMotions.recipe(BattleMotions.usage(d._motion_id,
		actor.weapon if actor != null else "", d._motion_gesture, d._motion_beat))
	var bone_name := "Head" if String(spec.get("emission", "main")) == "regard" else "RightHand"
	for child in f.get_children():
		var skeleton: Skeleton3D
		if child is KameModel:
			skeleton = (child as KameModel).skeleton
		elif child is CharacterModel:
			skeleton = (child as CharacterModel).skeleton
		if skeleton == null:
			continue
		for name_ in ["mixamorig_" + bone_name, "mixamorig:" + bone_name,
				"bete_museau", "aile_tete"]:
			var index := skeleton.find_bone(name_)
			if index >= 0:
				var world := skeleton.to_global(skeleton.get_bone_global_pose(index).origin)
				return d.stage.to_local(world)
	return d._chest(uid)
