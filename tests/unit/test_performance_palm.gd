extends GutTest
## Un rig simplifié conserve un repère de paume, sans inventer des os de doigt.
func _rig(thumb: bool = false, index: bool = true) -> Skeleton3D:
	var skel := Skeleton3D.new()
	add_child_autofree(skel)
	skel.add_bone("mixamorig_RightHand")
	skel.set_bone_rest(0,Transform3D.IDENTITY)
	if index:
		skel.add_bone("mixamorig_RightHandIndex1")
		skel.set_bone_parent(1,0)
		skel.set_bone_rest(1,Transform3D(Basis.IDENTITY,Vector3(.08,0,0)))
	if thumb:
		var id := skel.get_bone_count()
		skel.add_bone("mixamorig_RightHandThumb1")
		skel.set_bone_parent(id,0)
		skel.set_bone_rest(id,Transform3D(Basis.IDENTITY,Vector3(.015,0,.03)))
	skel.reset_bone_poses()
	return skel

func test_wrist_and_index_define_a_rest_palm_without_a_thumb() -> void:
	var rig := _rig()
	var palm := PerformanceReach.palm(rig,"RightHand",false)
	assert_false(palm.is_empty())
	assert_almost_eq((palm.center as Vector3).distance_to(Vector3(.04,0,0)),0.,.00001)
	assert_gt((palm.basis as Basis).y.dot(Vector3.DOWN),.999)
	assert_almost_eq((palm.basis as Basis).determinant(),1.,.00001)

func test_the_fallback_rotates_with_the_hand_and_matches_the_thumb_reference() -> void:
	var simple := _rig()
	var full := _rig(true)
	var turn := Quaternion(Vector3.BACK,PI/3.)
	for rig in [simple,full]: rig.set_bone_pose_rotation(0,turn)
	var a := PerformanceReach.palm(simple,"RightHand",false)
	var b := PerformanceReach.palm(full,"RightHand",false)
	assert_almost_eq((a.center as Vector3).distance_to(b.center),0.,.00001)
	assert_almost_eq((a.basis as Basis).get_rotation_quaternion().angle_to((b.basis as Basis).get_rotation_quaternion()),0.,.0001)
	assert_gt((a.basis as Basis).y.dot(turn*Vector3.DOWN),.999)

func test_a_rig_without_an_index_does_not_fabricate_a_palm() -> void:
	assert_true(PerformanceReach.palm(_rig(false,false),"RightHand",false).is_empty())

func test_essombas_coincident_knuckle_uses_the_measured_skin_surface() -> void:
	var model:=CharacterModel.create("essomba",{})
	add_child_autofree(model)
	await wait_physics_frames(6)
	var skel:=model.skeleton
	var wrist:=DialoguePose.bone_of(skel,"RightHand")
	var index:=DialoguePose.bone_of(skel,"RightHandIndex1")
	assert_lt(skel.get_bone_global_rest(wrist).origin.distance_to(skel.get_bone_global_rest(index).origin),.00001)
	var palm:=PerformanceReach.palm(skel,"RightHand",false)
	assert_false(palm.is_empty(),"paume mesurée malgré la phalange d’origine nulle")
	if palm.is_empty():return
	assert_gt((palm.center as Vector3).distance_to(palm.wrist),.01,"surface réelle, pas un poignet substitué")
	assert_almost_eq((palm.basis as Basis).determinant(),1.,.0001)

func test_the_measured_surface_stays_with_the_modified_hand_during_reading() -> void:
	var model:=CharacterModel.create("essomba",{})
	add_child_autofree(model)
	var pose:=PerformancePose.attach(model)
	pose.angles={"RightArm":[-45,0,20],"RightForeArm":[-55,0,0]}
	await wait_physics_frames(8)
	var palm:=PerformanceReach.palm(model.skeleton,"RightHand")
	var data: Array=DataFile.load_dict("res://data/personnages/mains.json").mains.essomba.paumes.Right.centre_m
	var expected: Vector3=pose.last_palm_frames.Right*Vector3(data[0],data[1],data[2])
	assert_lt((palm.center as Vector3).distance_to(expected),.0001,"repère exporté du geste, pas du repos après reset du moteur")
