extends RefCounted
## Détour autour d'un lit ou d'un groupe : seuls les repères explicitement déclarés changent.
static func prepare(spec:Dictionary,frames:Array) -> void:
 var zone:Dictionary=spec.contourne_zone
 var center:Vector2=Vector2(zone.centre[0],zone.centre[1])
 var half:Vector2=Vector2(zone.taille[0],zone.taille[1])*.5
 var start:Vector2=Vector2(frames[0].position[0],frames[0].position[1])
 var end:Vector2=Vector2(frames.back().position[0],frames.back().position[1])
 var points:=route(start,end,center-half,center+half)
 while points.size()<5:points.append(end)
 var yaw:float=frames[0].yaw
 for frame:Dictionary in frames:
  if frame.has("noeud_contour"):
   var point:Vector2=points[clampi(int(frame.noeud_contour),0,4)]
   frame.position=[point.x,point.y]
  if frame.has("cap_contour"):
   var index:int=clampi(int(frame.cap_contour),1,4)
   var delta:Vector2=points[index]-points[index-1]
   if delta.length()>.01:yaw=rad_to_deg(atan2(-delta.x,-delta.y))
   frame.yaw=yaw

static func route(start:Vector2,end:Vector2,low:Vector2,high:Vector2) -> Array[Vector2]:
 if start.x>low.x and start.x<high.x and start.y>low.y and start.y<high.y:
  var exits:Array[Vector2]=[Vector2(low.x-.02,start.y),Vector2(high.x+.02,start.y),Vector2(start.x,low.y-.02),Vector2(start.x,high.y+.02)]
  exits.sort_custom(func(a:Vector2,b:Vector2)->bool:return start.distance_squared_to(a)<start.distance_squared_to(b))
  var escaped:=route(exits[0],end,low,high)
  escaped.push_front(start)
  return escaped
 var nodes:Array[Vector2]=[start,end,low-Vector2.ONE*.02,Vector2(high.x+.02,low.y-.02),high+Vector2.ONE*.02,Vector2(low.x-.02,high.y+.02)]
 var costs:Array[float]=[0.,INF,INF,INF,INF,INF]
 var previous:Array[int]=[-1,-1,-1,-1,-1,-1]
 var visited:Array[int]=[]
 for turn in nodes.size():
  var current:=-1
  for i in nodes.size():
   if not i in visited and (current<0 or costs[i]<costs[current]):current=i
  if current<0 or is_inf(costs[current]):break
  if current==1:break
  visited.append(current)
  for next in nodes.size():
   if next in visited or next==current or blocked(nodes[current],nodes[next],low,high):continue
   var cost:=costs[current]+nodes[current].distance_to(nodes[next])
   if cost<costs[next]:costs[next]=cost;previous[next]=current
 var path:Array[Vector2]=[end]
 var at:=previous[1]
 while at>=0:path.push_front(nodes[at]);at=previous[at]
 if path.size()==1:path.push_front(start)
 return path

## Intersection avec l'intérieur du rectangle ; un segment parallèle extérieur reste libre.
static func blocked(a:Vector2,b:Vector2,low:Vector2,high:Vector2) -> bool:
 var enter:=0.;var leave:=1.;var delta:=b-a
 for axis in 2:
  if absf(delta[axis])<.00001:
   if a[axis]<=low[axis] or a[axis]>=high[axis]:return false
  else:
   var first:float=(low[axis]-a[axis])/delta[axis]
   var last:float=(high[axis]-a[axis])/delta[axis]
   enter=maxf(enter,minf(first,last));leave=minf(leave,maxf(first,last))
 return enter<leave
