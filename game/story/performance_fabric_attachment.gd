extends SkeletonModifier3D
## Une étoffe tenue par sa lisière reste verticale après le geste réel des doigts.
var item:Node3D
var grip_local:=Vector3.ZERO
var factor:=1.
var side:="Right"
var pinch_gap:=INF
var contact:=Vector3.INF
var place:Place
var span:=.4
var kept_lateral:=Vector3.INF
var initial_body:=Basis.IDENTITY
var previous_hand:Dictionary={}
func _process_modification_with_delta(_delta:float):
 if is_queued_for_deletion() or not is_instance_valid(item):return
 var skeleton:=get_skeleton()
 var wrist:=DialoguePose.bone_of(skeleton,side+"Hand")
 var index:=DialoguePose.bone_of(skeleton,side+"HandIndex3")
 var thumb:=DialoguePose.bone_of(skeleton,side+"HandThumb3")
 if wrist<0 or index<0 or thumb<0:return
 var a:=PerformanceReach.point(skeleton,index);var b:=PerformanceReach.point(skeleton,thumb)
 pinch_gap=a.distance_to(b)
 var palm:=PerformanceReach.palm(skeleton,side+"Hand",false)
 if palm.is_empty():return
 # Les repères de contact mesurés pointent vers l'intérieur de la peau.
 contact=(palm.center as Vector3)-(palm.basis as Basis).y*.010
 var model:Node=skeleton.get_parent()
 while model!=null and not (model is CharacterModel or model is KameModel):model=model.get_parent()
 if model==null:return
 var forward:Vector3=-(model as Node3D).global_basis.z;forward.y=0.;forward=forward.normalized()
 var at:=place.to_local(contact)
 var floor_y:=place.to_global(Vector3(at.x,place.layout.ground_y(at.x,at.z),at.z)).y
 # Avant que la main soit assez haute, l'étoffe se déploie sur le sol au lieu de le traverser.
 var sine:=clampf((contact.y-floor_y-.05)/maxf(span,.01),0.,1.)
 var lateral:=forward.cross(Vector3.UP).rotated(Vector3.UP,deg_to_rad(60.)*sine)
 if kept_lateral.is_finite():lateral=((model as Node3D).global_basis.orthonormalized()*initial_body.inverse()*kept_lateral).normalized()
 var horizontal:=Vector3.UP.cross(lateral)
 var down:=horizontal*sqrt(maxf(0.,1.-sine*sine))+Vector3.DOWN*sine
 var basis:=Basis(down,lateral.cross(down),lateral).scaled(Vector3.ONE*factor)
 var desired:=Transform3D(basis,contact-basis*grip_local)
 item.global_transform=desired
 item.force_update_transform()
 var previous:Dictionary={}
 if not previous_hand.is_empty():
  var old:=instance_from_id(int(previous_hand.skeleton)) as Skeleton3D
  if is_instance_valid(old):
   var other:=PerformanceReach.palm(old,str(previous_hand.hand),true)
   var marker:=item.find_child(str(previous_hand.grip),true,false) as Node3D
   if not other.is_empty() and marker!=null:
    var point:Vector3=other.center-(other.basis as Basis).y*.010
    var distance:=point.distance_to(desired*item.to_local(marker.global_position))
    previous={"point":point,"normal":(other.basis as Basis).y,"weight":1.-smoothstep(.015,.07,distance)}
 preload("res://game/story/performance_fabric_surface.gd").update(item,desired,{"point":contact,"normal":(palm.basis as Basis).y,"weight":1.},place,skeleton,side+"Hand",previous)
 # Publier aussi les maillages réattachés avant un rendu forcé dans cette même image.
 for node:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):node.force_update_transform()
 item.set_meta("tissu_lateral_monde",lateral)

static func bind(root:Node3D,skeleton:Skeleton3D,hand:String,world:Place,grip_name:String="Prise"):
 if root.has_meta("attache_tissu"):
  var old:=instance_from_id(int(root.get_meta("attache_tissu"))) as Node
  if is_instance_valid(old):old.queue_free()
 var marker:=root.find_child(grip_name,true,false) as Node3D
 if marker==null:return
 var attachment=load("res://game/story/performance_fabric_attachment.gd").new()
 attachment.item=root;attachment.grip_local=root.to_local(marker.global_position)
 attachment.factor=float(root.get_meta("echelle",1.));attachment.side=hand.trim_suffix("Hand")
 attachment.place=world;attachment.span=PropPlacer.bounds(root).size.x*attachment.factor
 var current:={"skeleton":skeleton.get_instance_id(),"hand":hand,"grip":grip_name}
 var previous:Dictionary=root.get_meta("tissu_main",{})
 if not previous.is_empty() and (int(previous.skeleton)!=skeleton.get_instance_id() or str(previous.hand)!=hand):attachment.previous_hand=previous
 root.set_meta("tissu_main",current)
 preload("res://game/story/performance_fabric_surface.gd").prepare(root)
 if root.has_meta("tissu_lateral_monde"):
  attachment.kept_lateral=root.get_meta("tissu_lateral_monde")
  var model:Node=skeleton.get_parent()
  while model!=null and not (model is CharacterModel or model is KameModel):model=model.get_parent()
  if model!=null:attachment.initial_body=(model as Node3D).global_basis.orthonormalized()
 # Le portage est calculé dans le monde, sans dépendre de la première mise à jour
 # différée du BoneAttachment3D receveur. Le parent garde seulement son rôle de propriétaire.
 root.top_level=true
 skeleton.add_child(attachment)
 root.set_meta("attache_tissu",attachment.get_instance_id())
 var identity:int=attachment.get_instance_id()
 root.tree_exiting.connect(func():
  var node:=instance_from_id(identity) as Node
  if is_instance_valid(node):node.queue_free(),CONNECT_ONE_SHOT)
