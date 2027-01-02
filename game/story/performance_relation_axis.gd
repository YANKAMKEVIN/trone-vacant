extends RefCounted
## Axe écrit autour de deux vrais interlocuteurs ; leur position d'arrivée reste libre.
static func prepare(place:Place,shot:Dictionary,insert:bool=false)->void:
 var rule:Dictionary=shot.get("axe_relation",{})
 if rule.is_empty():return
 var source:=StagingCast.find(place,place.story.cast,str(rule.get("acteur","")))
 var target:=StagingCast.find(place,place.story.cast,str(rule.get("partenaire","")))
 var a:=_pivot(source);var b:=_pivot(target)
 if a==null or b==null:return
 var direction:=b.global_position-a.global_position;direction.y=0.
 if direction.length()<.1:return
 var eye:=a.global_position+direction.normalized().rotated(Vector3.UP,deg_to_rad(float(rule.get("angle_deg",50.))))*float(rule.get("distance",3.7))+Vector3.UP*float(rule.get("hauteur",1.75))
 var aim:=a.global_position+Vector3.UP*float(rule.get("vise_y",1.))
 shot.de=_local(place,eye)
 shot["point" if insert else "regard"]=_local(place,aim)
static func _pivot(found:Dictionary)->Node3D:
 var root:=found.get("body") as Node3D
 return root if root!=null else found.get("frame") as Node3D
static func _local(place:Place,point:Vector3)->Array:
 var p:=place.to_local(point)
 return [p.x,p.y-place.layout.ground_y(p.x,p.z),p.z]
