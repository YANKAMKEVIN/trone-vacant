extends GutTest
## Ouvrir la main ne doit pas recourber un doigt déjà dans son repos, quel que soit le rig.
func test_surface_contact_preserves_the_open_finger_shape_relative_to_the_palm() -> void:
 for who: String in ["akissi","alma","essomba"]:
  var model := CharacterModel.create(who,{})
  add_child_autofree(model)
  await wait_process_frames(2)
  model.player.pause()
  var skel := model.skeleton
  var wrist := DialoguePose.bone_of(skel,"LeftHand")
  var finger := DialoguePose.bone_of(skel,"LeftHandIndex3")
  assert_gte(wrist,0,who+": poignet réel")
  assert_gte(finger,0,who+": phalange réelle")
  if wrist < 0 or finger < 0: continue
  var fingers: Array[String] = []
  for digit: String in ["Thumb","Index","Middle","Ring","Pinky"]:
   if DialoguePose.bone_of(skel,"LeftHand"+digit+"1") >= 0: fingers.append(digit)
  print("FINGER_CHAINS ",who," ",fingers)
  skel.reset_bone_poses()
  var probe := Vector3(0,.015,0)
  var expected := skel.get_bone_global_rest(wrist).affine_inverse() * (skel.get_bone_global_rest(finger) * probe)
  var palm := PerformanceReach.palm(skel,"LeftHand",false)
  assert_false(palm.is_empty(),who+": paume mesurable")
  if palm.is_empty(): continue
  PerformanceReach.touch_surface(skel,model,"Left",palm.center,1.0,true,palm.basis.y)
  var actual := skel.get_bone_global_pose(wrist).affine_inverse() * (skel.get_bone_global_pose(finger) * probe)
  var error := actual.distance_to(expected)
  print("FINGER_REST_ERROR ",who," ",error)
  assert_lt(error,.002,who+": le doigt ouvert garde sa forme quand la paume est orientée")
