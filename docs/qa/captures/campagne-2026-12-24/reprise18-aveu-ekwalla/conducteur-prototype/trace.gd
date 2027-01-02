extends Node
var place:Place
var folder:String
var hand:Node
var body:Node
var frames:Node
var rows:Array=[]
var previous:=Vector3.INF
var last_id:=""
var observed_id:=""
func _take()->ScenePerformance:
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id in ["aveu_couteau","aveu_interposition","aveu_renoncement"] and node.actors.has("ekwalla") and node.objects.has("couteau_ekwalla"):return node
 return null
func _process(_delta:float):
 var take:=_take()
 if take==null or not take.playing:return
 var actor:Dictionary=take.actors.ekwalla
 if not is_instance_valid(hand) or observed_id!=take.id:
  observed_id=take.id
  for old:Node in [hand,body,frames]:
   if is_instance_valid(old):old.queue_free()
  frames=null
  hand=load("res://tests/helpers/skin_contact_probe.gd").new();hand.model=actor.model;hand.side="Right";actor.model.skeleton.add_child(hand)
  body=load("res://tests/helpers/skin_contact_probe.gd").new();body.model=actor.model;body.triangle_exclude=PackedStringArray(["Hand"]);actor.model.skeleton.add_child(body)
 if not is_instance_valid(frames):frames=load("res://build/aveu_target/frame_probe.gd").new();actor.model.skeleton.add_child(frames)
 hand.requested=true;body.requested=true;frames.requested=true
func record():
 var take:=_take()
 if take==null or not take.playing or not is_instance_valid(hand):return
 if hand.frame!=Engine.get_process_frames() or body.frame!=hand.frame:return
 var knife:Node3D=take.objects.couteau_ekwalla.node
 var actor:Dictionary=take.actors.ekwalla
 var hip:Transform3D=frames.report.get("Hips",Transform3D.IDENTITY)
 var local:=hip.affine_inverse()*knife.global_transform;var scale:Vector3=actor.model.skeleton.global_basis.get_scale().abs();var offset:=local.origin*scale;var degrees:=local.basis.orthonormalized().get_euler()*180./PI
 var holder:=knife.get_parent() as BoneAttachment3D
 var held:=holder!=null and holder.bone_idx==DialoguePose.bone_of(actor.model.skeleton,"RightHand")
 var row:={"prise":take.id,"temps":take.time,"image":Engine.get_process_frames(),"tenu":held,"ordre_modificateurs":hand.get_index()>actor.pose.get_index() and body.get_index()>actor.pose.get_index() and frames.get_index()>actor.pose.get_index(),"decalage_hanche":[offset.x,offset.y,offset.z],"rotation_hanche":[degrees.x,degrees.y,degrees.z]}
 if held:
  var hand_world:Transform3D=actor.pose.last_palm_frames.Right
  var values:Array=take.spec.objets.couteau_ekwalla[0].decalage
  var origin:=hand_world*(Vector3(values[0],values[1],values[2])/scale)
  row.erreur_attache=knife.global_position.distance_to(origin)
 if last_id!=take.id:previous=Vector3.INF;last_id=take.id
 if previous!=Vector3.INF:row.deplacement=knife.global_position.distance_to(previous)
 previous=knife.global_position
 var mesh:=knife.get_child(0) as MeshInstance3D;var faces:=mesh.mesh.get_faces()
 var weapon=load("res://tests/helpers/skin_contact_probe.gd").new()
 var actual:=mesh.global_transform
 for i in range(0,faces.size()-2,3):weapon.triangles.append([actual*faces[i],actual*faces[i+1],actual*faces[i+2]])
 var check=load("res://tests/helpers/skin_intersections.gd")
 row.croisements_main=int(check.measure(hand,weapon).crossings)
 row.croisements_corps=int(check.measure(weapon,body).crossings)
 weapon.free();rows.append(row)
func _exit_tree():
 FileAccess.open(folder.path_join("contacts-apres-rendu.json"),FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
