extends SkeletonModifier3D
## Après le geste de la main : le poids du bronze reste vertical, le cordon suit les doigts.
var owner_pendant: Node3D
var pinch_gap := INF
func _process_modification_with_delta(_delta: float) -> void:
	if not is_instance_valid(owner_pendant) or not is_instance_valid(owner_pendant.item):return
	var skeleton:=get_skeleton()
	var wrist:=DialoguePose.bone_of(skeleton,"RightHand")
	var index:=DialoguePose.bone_of(skeleton,"RightHandIndex3")
	var thumb:=DialoguePose.bone_of(skeleton,"RightHandThumb3")
	if wrist<0 or index<0 or thumb<0:return
	var a:=PerformanceReach.point(skeleton,index)
	var b:=PerformanceReach.point(skeleton,thumb)
	pinch_gap=a.distance_to(b)
	var grip:=a.lerp(b,.35)
	var z:=Vector3(1,0,1).normalized()
	var basis:=Basis(Vector3.UP.cross(z),Vector3.UP,z).scaled(Vector3.ONE*.8)
	var desired:=Transform3D(basis,grip-basis*Vector3(-.006,.048,0))
	var hand:=skeleton.global_transform*skeleton.get_bone_global_pose(wrist)
	owner_pendant.item.transform=hand.affine_inverse()*desired
	owner_pendant.draw_cord(grip)
