extends RefCounted
## Option d'entrée : recentrer puis élargir pour les vrais visages présents, sans déplacer les corps.
## Sans `inclure` ni `axe_relation`, le cadre écrit reste identique.
static func prepare(place:Place,spec:Dictionary) -> void:
 for shot:Dictionary in spec.get("plans",[]):
  preload("res://game/story/performance_relation_axis.gd").prepare(place,shot)
  if not shot.has("inclure"):continue
  var framed:=_fit(place,shot,shot.de,shot.regard,float(shot.get("champ",43.)))
  shot.de=framed.de;shot.regard=framed.vise
 for insert:Dictionary in spec.get("inserts",{}).values():
  preload("res://game/story/performance_relation_axis.gd").prepare(place,insert,true)
  if not insert.has("inclure") or not insert.has("de"):continue
  var framed:=_fit(place,insert,insert.de,insert.point,float(insert.get("champ",43.)))
  insert.de=framed.de;insert.regard_camera=framed.vise

static func _fit(place:Place,rule:Dictionary,from:Array,to:Array,fov:float) -> Dictionary:
 var eye:=_world(place,from);var aim:=_world(place,to)
 var faces:Array[Vector3]=[]
 for who:String in rule.inclure:
  var body:=StagingCast.find(place,place.story.cast,who)
  if body.is_empty():continue
  var face:=StagingCast.face_of(body,1.48)
  for offset:Vector3 in [Vector3.ZERO,Vector3.UP*.2,Vector3.DOWN*.15,Vector3.RIGHT*.2,Vector3.LEFT*.2]:faces.append(face+offset)
 for point:Array in rule.get("inclure_points",[]):faces.append(_world(place,point))
 var size:=place.get_viewport().get_visible_rect().size
 var framed:=fit(eye,aim,fov,size.x/maxf(1.,size.y),faces,float(rule.get("distance_max",8.)))
 return {"de":_local(place,framed.oeil),"vise":_local(place,framed.vise)}

static func _world(place:Place,p:Array) -> Vector3:
 return place.to_global(Vector3(p[0],place.layout.ground_y(p[0],p[2])+float(p[1]),p[2]))
static func _local(place:Place,p:Vector3) -> Array:
 var local:=place.to_local(p)
 return [local.x,local.y-place.layout.ground_y(local.x,local.z),local.z]

static func fit(eye:Vector3,aim:Vector3,fov:float,aspect:float,points:Array[Vector3],limit:float=8.) -> Dictionary:
 if points.is_empty() or eye.distance_to(aim)<.01:return {"oeil":eye,"vise":aim}
 var forward:Vector3=(aim-eye).normalized();var right:=forward.cross(Vector3.UP).normalized();var up:=right.cross(forward)
 var half:=tan(deg_to_rad(clampf(fov,1.,120.))*.5)
 var back:Vector3=-forward;var distance:=eye.distance_to(aim);var maximum:=maxf(distance,limit)
 for attempt in 32:
  var min_x:=-INF;var max_x:=INF;var min_y:=-INF;var max_y:=INF
  var valid:=true
  for point:Vector3 in points:
   var delta:=point-eye;var depth:=delta.dot(forward)
   if depth<=.05:valid=false;break
   var span:=depth*half;var x:=delta.dot(right);var y:=delta.dot(up)
   min_x=maxf(min_x,x-span*aspect*.86);max_x=minf(max_x,x+span*aspect*.86)
   min_y=maxf(min_y,y-span*.82);max_y=minf(max_y,y+span*.1)
  if valid and min_x<=max_x and min_y<=max_y:
   var shift:=right*clampf(0.,min_x,max_x)+up*clampf(0.,min_y,max_y)
   return {"oeil":eye+shift,"vise":aim+shift}
  distance=minf(maximum,distance*1.08);eye=aim+back*distance
  if distance>=maximum:break
 return {"oeil":eye,"vise":aim}

## Les visages restent dans la zone supérieure, au-dessus du panneau et de ses boutons.
static func contains(eye:Vector3,aim:Vector3,fov:float,aspect:float,points:Array[Vector3]) -> bool:
 var forward:Vector3=(aim-eye).normalized();var right:=forward.cross(Vector3.UP).normalized();var up:=right.cross(forward)
 var half:=tan(deg_to_rad(clampf(fov,1.,120.))*.5)
 for point:Vector3 in points:
  var delta:=point-eye;var depth:=delta.dot(forward)
  if depth<=.05:return false
  var y:=delta.dot(up)/(depth*half)
  if absf(delta.dot(right))>depth*half*maxf(.1,aspect)*.86001 or y>.82001 or y<-.10001:return false
 return true
