extends RefCounted
## Option locale : marche et virages crédibles, puis même geste, lumière et montage décalés ensemble.
static func prepare(spec:Dictionary,frames:Array) -> void:
 var rule:Dictionary=spec.get("rythme_approche",{})
 if rule.is_empty():return
 var last:=int(rule.get("dernier",-1))
 if last<1 or last>=frames.size():return
 var clock:Array=[[float(frames[0].temps),float(frames[0].temps)]]
 var elapsed:=float(frames[0].temps)
 for i in range(1,last+1):
  var a:Dictionary=frames[i-1];var b:Dictionary=frames[i]
  var distance:=Vector2(float(a.position[0]),float(a.position[1])).distance_to(Vector2(float(b.position[0]),float(b.position[1])))
  var angle:=absf(rad_to_deg(angle_difference(deg_to_rad(float(a.yaw)),deg_to_rad(float(b.yaw)))))
  var duration:=.04
  if distance>.01:duration=maxf(.45,1.5*distance/maxf(.1,float(rule.get("vitesse",1.6))))
  elif angle>2.:duration=maxf(.22,1.5*angle/maxf(30.,float(rule.get("rotation_deg_s",180.))))
  elapsed+=duration;clock.append([float(b.temps),elapsed])
 spec["_horloge_approche"]=clock
 for section:String in ["heros","acteurs"]:
  for track:Array in spec.get(section,{}).values():
   for frame:Dictionary in track:frame.temps=at(spec,float(frame.temps))
 var original:=0.
 for plan:Dictionary in spec.get("plans",[]):
  var end:=original+float(plan.duree)
  plan.duree=at(spec,end)-at(spec,original);original=end
 for phases:Array in spec.get("objets",{}).values():
  for phase:Dictionary in phases:
   for key:String in ["temps","debut","fin","disparait"]:
    if phase.has(key):phase[key]=at(spec,float(phase[key]))
 for witness:Dictionary in spec.get("temoins",{}).values():
  if not witness.has("debut_yeux"):continue
  var start:=float(witness.debut_yeux)
  witness.debut_yeux=at(spec,start)
  if witness.has("duree_yeux"):witness.duree_yeux=at(spec,start+float(witness.duree_yeux))-at(spec,start)
 spec.duree=at(spec,float(spec.duree))

static func at(spec:Dictionary,time:float) -> float:
 var clock:Array=spec.get("_horloge_approche",[])
 if clock.is_empty():return time
 if time<=float(clock[0][0]):return time
 for i in range(1,clock.size()):
  if time<=float(clock[i][0]):
   var k:=inverse_lerp(float(clock[i-1][0]),float(clock[i][0]),time)
   return lerpf(float(clock[i-1][1]),float(clock[i][1]),k)
 return time+float(clock.back()[1])-float(clock.back()[0])
