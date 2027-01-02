extends SkeletonModifier3D
var requested:=false
var report:Dictionary={}
func _process_modification_with_delta(_delta:float):
 if not requested:return
 requested=false
 var skel:=get_skeleton()
 for name_:String in ["RightHand","Hips"]:report[name_]=skel.global_transform*skel.get_bone_global_pose(DialoguePose.bone_of(skel,name_))
