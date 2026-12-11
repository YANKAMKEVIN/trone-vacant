extends GutTest
## Clips de combat communs (lot A2) : un jeu d'animations Mixamo recopié sur chaque modèle
## humain, pistes refaites pour son squelette, os absents ignorés, hanches à sa taille.


## Source d'essai : un squelette Mixamo minimal (hanches à 1 m, bras droit) et un clip
## « frappe_lance » qui lève le bras, avance les hanches et touche un os inconnu.
func _source() -> Dictionary:
	var anim := Animation.new()
	anim.length = 0.8
	var rot := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(rot, NodePath("Armature/Skeleton3D:mixamorig_RightArm"))
	anim.track_insert_key(rot, 0.0, Quaternion.IDENTITY)
	anim.track_insert_key(rot, 0.4, Quaternion(Vector3.FORWARD, 1.2))
	var pos := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(pos, NodePath("Armature/Skeleton3D:mixamorig_Hips"))
	anim.track_insert_key(pos, 0.0, Vector3(0, 1.0, 0))
	anim.track_insert_key(pos, 0.4, Vector3(0, 1.0, 0.3))
	var odd := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(odd, NodePath("Armature/Skeleton3D:mixamorig_Queue"))
	anim.track_insert_key(odd, 0.0, Quaternion.IDENTITY)
	return {"animations": {"frappe_lance": anim}, "hanches": 1.0}


func test_clips_are_retargeted_onto_each_human_model() -> void:
	for id in ["alma", "garde_essomba"]:
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_eq(CombatClips.attach(body.player, body.skeleton, _source()), 1, id)
		var anim := body.player.get_animation("combat/frappe_lance")
		assert_not_null(anim, id)
		assert_eq(anim.get_track_count(), 2, "%s : l'os inconnu est ignoré" % id)
		var root := body.player.get_node(body.player.root_node)
		for t in anim.get_track_count():
			var path := anim.track_get_path(t)
			assert_not_null(root.get_node_or_null(NodePath(path.get_concatenated_names())), "%s : %s" % [id, path])
		var hips := CombatClips.hips_height(body.skeleton)
		var moved: Vector3 = anim.track_get_key_value(1, 1)
		assert_almost_eq(moved.y, hips, 0.01, "%s : les hanches suivent sa taille" % id)


func test_a_model_plays_a_combat_gesture_then_rests() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	CombatClips.attach(body.player, body.skeleton, _source())
	var saved := CombatClips._data
	CombatClips._data = {"usages": {"frappe_lance": "frappe_lance"}}
	assert_almost_eq(body.play_combat("frappe_lance"), 0.8, 0.001)
	assert_eq(body.player.current_animation, "combat/frappe_lance")
	assert_eq(body.play_combat("victoire"), 0.0, "un geste absent ne joue rien")
	CombatClips._data = saved


func test_without_a_source_nothing_changes() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	assert_eq(CombatClips.attach(body.player, body.skeleton, {}), 0 if CombatClips.source().is_empty() else
		CombatClips.source()["animations"].size())
	if CombatClips.source().is_empty():
		assert_eq(body.play_combat("frappe_lance"), 0.0, "pas de clip : le geste garde son élan")


## Source réelle (Mixamo, en T) sur un modèle bras le long du corps : la pose de repos de la
## source, recopiée, remet le bras du modèle à l'horizontale comme dans la source.
func test_rest_pose_is_matched_bone_by_bone() -> void:
	var src := CombatClips.source()
	assert_false(src.is_empty(), "la source des clips existe")
	var rest: Dictionary = src["repos"]
	for id in ["alma", "garde_essomba", "kame"]:
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		body.player.stop()
		var sk := body.skeleton
		var table := ClipRetarget.offsets(rest, sk)
		for b in sk.get_bone_count():
			var name := sk.get_bone_name(b)
			if not rest.has(name):
				continue
			var p := sk.get_bone_parent(b)
			var parent := sk.get_bone_name(p) if p >= 0 else ""
			var local: Quaternion = ((rest[parent] as Transform3D).affine_inverse() * rest[name]).basis.get_rotation_quaternion() \
				if p >= 0 and rest.has(parent) else (rest[name] as Transform3D).basis.get_rotation_quaternion()
			sk.set_bone_pose_rotation(b, ClipRetarget.convert(local, name, parent, table))
		sk.force_update_all_bone_transforms()
		for pair in [["mixamorig_LeftArm", "mixamorig_LeftForeArm"], ["mixamorig_RightForeArm", "mixamorig_RightHand"]]:
			var a := sk.get_bone_global_pose(sk.find_bone(pair[0])).origin
			var c := sk.get_bone_global_pose(sk.find_bone(pair[1])).origin
			var want := ((rest[pair[1]] as Transform3D).origin - (rest[pair[0]] as Transform3D).origin).normalized()
			assert_lt(rad_to_deg((c - a).normalized().angle_to(want)), 12.0, "%s : %s" % [id, pair[0]])


func test_every_usage_has_its_clip_and_a_sane_impact() -> void:
	var anims: Dictionary = CombatClips.source()["animations"]
	for usage: String in CombatClips.data()["usages"]:
		assert_true(anims.has(CombatClips.clip_of(usage)), usage)
		var length := (anims[CombatClips.clip_of(usage)] as Animation).length
		assert_between(CombatClips.impact_of(usage), 0.0, length, usage)
		assert_lt(length, 3.0, "%s : passage court pour le rythme du combat" % usage)


## Outil de fabrication : un passage gardé est ramené à zéro, ses bornes échantillonnées.
func test_trim_keeps_the_span_from_zero() -> void:
	var tool := load("res://tools/assets/mixamo_clips.gd")
	var anim := Animation.new()
	anim.length = 2.0
	var pos := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(pos, NodePath("Skeleton3D:mixamorig_Hips"))
	anim.track_insert_key(pos, 0.0, Vector3(0, 1, 0))
	anim.track_insert_key(pos, 2.0, Vector3(2, 1, 4))
	var cut: Animation = tool.trim(anim, 0.5, 1.5)
	assert_almost_eq(cut.length, 1.0, 0.001)
	assert_almost_eq(cut.position_track_interpolate(0, 0.0).x, 0.5, 0.001)
	tool.hold_in_place(cut)
	assert_almost_eq(cut.position_track_interpolate(0, 1.0).z, 1.0, 0.001, "hanches sur place")
