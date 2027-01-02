extends RefCounted
## Anime le vrai décor et ses passagers, sans créer de seconde coque.
const HOME := "interpretation_decor_origine"
const FLOAT := "interpretation_decor_flottaison"
const OWNER := "interpretation_decor_proprietaire"

static func update(take:ScenePerformance,key:String,phases:Array,at:float)->void:
 var boat:=take.place.get_node_or_null("Salle/Batisses/"+str(phases[0].get("id",""))) as Node3D
 if boat==null:return
 var owner_id:=take.get_instance_id()
 if not boat.has_meta(HOME):boat.set_meta(HOME,boat.transform)
 if int(boat.get_meta(OWNER,0))!=owner_id:
  boat.set_meta(OWNER,owner_id)
  var identity:=boat.get_instance_id()
  take.tree_exiting.connect(func():_restore(identity,owner_id),CONNECT_ONE_SHOT)
 var a:Dictionary=phases[0];var b:Dictionary=a
 for i in phases.size():
  if float(phases[i].get("temps",0.))<=at:a=phases[i];b=phases[mini(i+1,phases.size()-1)]
 var start:=float(a.get("temps",0.));var end:=float(b.get("temps",start))
 var weight:=smoothstep(start,maxf(start+.001,end),at) if end>start else 0.
 var p:Array=a.get("position",[]);var target:Array=b.get("position",p)
 if p.size()!=3 or target.size()!=3:return
 var motion:=boat.get_node_or_null("Vent") as WindMotion
 if bool(phases[0].get("fige_flottaison",false)) and motion!=null and is_instance_valid(motion.floating):
  if not boat.has_meta(FLOAT):boat.set_meta(FLOAT,{"active":motion.is_processing(),"position":motion.floating.position})
  motion.set_process(false);motion.floating.position=Vector3.ZERO
 var home:Transform3D=boat.get_meta(HOME)
 boat.transform=home
 boat.position=Vector3(p[0],p[1],p[2]).lerp(Vector3(target[0],target[1],target[2]),weight)
 var displacement:=boat.get_parent_node_3d().global_basis*(boat.position-home.origin)
 # _apply a déjà remis chaque corps sur sa trajectoire absolue : aucun cumul entre images.
 for who:String in phases[0].get("passagers",[]):
  if take.actors.has(who):
   var body:=take.actors[who].body as Node3D
   if is_instance_valid(body):body.global_position+=displacement
  elif who==take.place.player.hero and not take.hero.is_empty():take.place.player.global_position+=displacement
 take.objects[key]={"phase":0,"decor_id":boat.get_instance_id(),"deplacement":displacement}

static func _restore(identity:int,owner_id:int)->void:
 var node:=instance_from_id(identity) as Node3D
 if not is_instance_valid(node) or int(node.get_meta(OWNER,0))!=owner_id:return
 if node.has_meta(HOME):node.transform=node.get_meta(HOME)
 if node.has_meta(FLOAT):
  var motion:=node.get_node_or_null("Vent") as WindMotion
  var previous:Dictionary=node.get_meta(FLOAT)
  if motion!=null:
   motion.set_process(bool(previous.active))
   if is_instance_valid(motion.floating):motion.floating.position=previous.position
  node.remove_meta(FLOAT)
 node.remove_meta(HOME);node.remove_meta(OWNER)
