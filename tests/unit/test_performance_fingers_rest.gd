extends GutTest
const Fingers=preload("res://game/characters/performance_fingers.gd")
func _rig() -> Skeleton3D:
 var skel:=Skeleton3D.new();add_child_autofree(skel)
 for side:String in ["Left","Right"]:
  for suffix:String in ["HandIndex1","HandThumb1"]:
   skel.add_bone("mixamorig_"+side+suffix)
   var index:=skel.get_bone_count()-1
   skel.set_bone_rest(index,Transform3D(Basis(Quaternion(Vector3.RIGHT,.12)),Vector3.ZERO))
   skel.set_bone_pose_rotation(index,Quaternion(Vector3.RIGHT,.72))
 return skel
func test_absent_or_zero_rest_keeps_the_existing_fingers() -> void:
 for angles:Dictionary in [{},{"_doigts_repos_Left":[0,0,0]},{"_doigts_repos_Left":[-1,0,0]}]:
  var skel:=_rig();Fingers.apply(skel,angles)
  for index:int in skel.get_bone_count():assert_almost_eq(skel.get_bone_pose_rotation(index).get_angle(),.72,.0001)
func test_full_rest_uses_the_real_rest_rotation_on_one_side_only() -> void:
 var skel:=_rig();Fingers.apply(skel,{"_doigts_repos_Left":[2,0,0]})
 assert_almost_eq(skel.get_bone_pose_rotation(0).get_angle(),.12,.0001)
 for index:int in [1,2,3]:assert_almost_eq(skel.get_bone_pose_rotation(index).get_angle(),.72,.0001,"pouce et autre main intacts")
 assert_eq(skel.get_bone_count(),4,"aucune phalange manquante inventée")
func test_partial_rest_blends_smoothly_instead_of_snapping() -> void:
 var skel:=_rig();Fingers.apply(skel,{"_doigts_repos_Left":[.5,0,0]})
 assert_almost_eq(skel.get_bone_pose_rotation(0).get_angle(),.42,.0001)
