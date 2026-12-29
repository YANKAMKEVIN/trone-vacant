extends GutTest
const Fingers := preload("res://game/characters/performance_fingers.gd")
func test_the_real_thumb_opens_away_from_the_palm_without_moving_the_wrist() -> void:
 var model:=CharacterModel.create("akissi",{})
 add_child_autofree(model)
 await wait_physics_frames(3)
 model.player.stop()
 var skel:=model.skeleton
 var palm:=PerformanceReach.palm(skel,"LeftHand",false)
 var thumb:=DialoguePose.bone_of(skel,"LeftHandThumb3")
 var hand:=DialoguePose.bone_of(skel,"LeftHand")
 var before:=PerformanceReach.point(skel,thumb)
 var wrist:=PerformanceReach.point(skel,hand)
 var count:=skel.get_bone_count()
 Fingers.apply(skel,{"_pouce_Left":[35,0,0]})
 var after:=PerformanceReach.point(skel,thumb)
 assert_gt((after-before).dot((palm.basis as Basis).y),.005,"le pouce sort de la surface au lieu de s’y enfoncer")
 assert_lt(PerformanceReach.point(skel,hand).distance_to(wrist),.00001)
 assert_eq(skel.get_bone_count(),count)
 model.free()

func test_a_rig_without_a_thumb_does_not_invent_one() -> void:
 var model:=CharacterModel.create("essomba",{})
 add_child_autofree(model)
 await wait_physics_frames(3)
 model.player.stop()
 var skel:=model.skeleton
 assert_eq(DialoguePose.bone_of(skel,"LeftHandThumb1"),-1)
 var count:=skel.get_bone_count()
 Fingers.apply(skel,{"_pouce_Left":[35,0,0]})
 assert_eq(skel.get_bone_count(),count)
 model.free()
