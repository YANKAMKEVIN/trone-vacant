extends SkeletonModifier3D
## Une hampe verticale tenue par une vraie paume, sans hériter des rotations parasites du poignet.
var item:Node3D
var frame:Node3D
var side:String
var radius:=.018
var grip_local:=Vector3.INF
func _process_modification_with_delta(_delta:float):
 if is_queued_for_deletion() or not is_instance_valid(item) or not is_instance_valid(frame):return
 var skel:=get_skeleton();var palm:=PerformanceReach.palm(skel,side+"Hand",false)
 if palm.is_empty():return
 var along:=frame.global_basis.y.normalized()
 var torso:=PerformanceReach.point(skel,DialoguePose.bone_of(skel,"Spine2"))
 var normal:Vector3=torso-palm.center
 normal=(normal-along*normal.dot(along)).normalized()
 if normal.length_squared()<.5:normal=-frame.global_basis.x.normalized()
 var center:Vector3=palm.center-normal*radius
 var fingers:=frame.global_basis.z.normalized()
 fingers=(fingers-normal*fingers.dot(normal)).normalized()
 PerformanceReach.touch_surface(skel,frame,side,center+normal*radius,1.,false,normal,fingers)
 palm=PerformanceReach.palm(skel,side+"Hand",false)
 center=palm.center-normal*radius
 if grip_local!=Vector3.INF:
  var hand:=DialoguePose.bone_of(skel,side+"Hand")
  center=(skel.global_transform*skel.get_bone_global_pose(hand))*grip_local
 var across:=frame.global_basis.z.normalized()
 var basis:=Basis(across,along,across.cross(along))*float(item.get_meta("echelle",1.))
 item.global_transform=Transform3D(basis,center);item.force_update_transform()
 for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):mesh.force_update_transform()
static func bind(root:Node3D,skeleton:Skeleton3D,body:Node3D,hand:String,shaft_radius:float,local_grip:Array=[]):
 release(root)
 var attachment=load("res://game/story/performance_one_hand_prop.gd").new()
 attachment.item=root;attachment.frame=body;attachment.side=hand;attachment.radius=shaft_radius
 if local_grip.size()==3:attachment.grip_local=Vector3(local_grip[0],local_grip[1],local_grip[2])
 root.top_level=true;skeleton.add_child(attachment)
 var identity:int=attachment.get_instance_id();root.set_meta("attache_une_main",identity)
 root.tree_exiting.connect(func():
  var node:=instance_from_id(identity) as Node
  if is_instance_valid(node):node.queue_free(),CONNECT_ONE_SHOT)
static func release(root:Node3D):
 if not root.has_meta("attache_une_main"):return
 var node:=instance_from_id(int(root.get_meta("attache_une_main"))) as Node
 if is_instance_valid(node):node.queue_free()
 root.remove_meta("attache_une_main")
