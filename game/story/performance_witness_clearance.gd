extends RefCounted
## Un compagnon déjà présent libère l'appui du soignant par un pas de recul, seulement si nécessaire.
static func prepare(spec:Dictionary,place:Place) -> void:
 var rules:Array=spec.get("degage_temoins",[])
 if spec.has("degage_temoin"):rules=[spec.degage_temoin]+rules
 for rule:Dictionary in rules:_one(spec,place,rule)

static func _one(spec:Dictionary,place:Place,rule:Dictionary)->void:
 if rule.is_empty():return
 var who:=str(rule.get("acteur",""));var found:=StagingCast.find(place,place.story.cast,who)
 var frame:=found.get("frame") as Node3D
 if frame==null:return
 var body:=found.get("body") as Node3D
 if body==null:body=frame.get_parent() as Node3D
 if body==null:return
 var at:=place.to_local(body.global_position);var start:=Vector2(at.x,at.z)
 var center:Array=rule.centre
 if start.distance_to(Vector2(center[0],center[1]))>float(rule.get("rayon",1.)):return
 var target:Array=rule.vers;var motion:=Vector2(target[0],target[1])-start
 if motion.length()<.05:return
 var yaw:=rad_to_deg(atan2(motion.x,motion.y)) # Le corps reste tourné vers le malade pendant le recul.
 var duration:=maxf(2.4,float(rule.get("duree",2.4)))
 var first:={"temps":0.,"position":[start.x,start.y],"yaw":rad_to_deg(body.rotation.y),"pose":"temoin_degage","regard":str(rule.get("regard","")),"humeur":"tristesse","expression":.3,"souffle":.1}
 var turn:Dictionary=first.duplicate(true);turn.temps=.4;turn.yaw=yaw
 var arrived:Dictionary=turn.duplicate(true);arrived.temps=duration-.4;arrived.position=target.duplicate()
 var held:Dictionary=arrived.duplicate(true);held.temps=duration
 if not spec.has("acteurs"):spec.acteurs={}
 if not spec.has("poses"):spec.poses={}
 if not spec.has("allures_inversees"):spec.allures_inversees={}
 spec.acteurs[who]=[first,turn,arrived,held];spec.allures_inversees[who]=true
 spec.poses.temoin_degage={"Spine":[3,0,0],"Head":[8,0,0],"LeftForeArm":[-8,0,0],"RightForeArm":[-8,0,0]}
 var extra:=maxf(0.,duration-float(spec.duree));spec.duree=float(spec.duree)+extra
 if not spec.get("plans",[]).is_empty():spec.plans.back().duree=float(spec.plans.back().duree)+extra
