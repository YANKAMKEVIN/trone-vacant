extends RefCounted
## Détour autour d'un lit ou d'un groupe : seuls les repères explicitement déclarés changent.
static func prepare(spec:Dictionary,frames:Array) -> void:
 var zone:Dictionary=spec.contourne_zone
 var center:Vector2=Vector2(zone.centre[0],zone.centre[1])
 var half:Vector2=Vector2(zone.taille[0],zone.taille[1])*.5
 var start:Vector2=Vector2(frames[0].position[0],frames[0].position[1])
 var destination:Array=zone.get("arrivee",frames.back().position)
 var end:Vector2=Vector2(destination[0],destination[1])
 var points:=route(start,end,center-half,center+half,spec.get("_obstacles_contour",[]))
 if points.is_empty():
  spec["_contour_indisponible"]=true
  for frame:Dictionary in frames:frame.position=[start.x,start.y]
  return
 if points.size()>5:_expand(spec,frames,points.size())
 while points.size()<5:points.append(end)
 var yaw:float=frames[0].yaw
 for frame:Dictionary in frames:
  if frame.has("noeud_contour"):
   var point:Vector2=points[clampi(int(frame.noeud_contour),0,points.size()-1)]
   frame.position=[point.x,point.y]
  if frame.has("cap_contour"):
   var index:int=clampi(int(frame.cap_contour),1,points.size()-1)
   var delta:Vector2=points[index]-points[index-1]
   if delta.length()>.01:yaw=rad_to_deg(atan2(-delta.x,-delta.y))
   frame.yaw=yaw

static func _expand(spec:Dictionary,frames:Array,count:int) -> void:
 var last:=int(spec.get("rythme_approche",{}).get("dernier",-1))
 if last<1 or last>=frames.size():return
 var begin:Dictionary=frames[0];var finish:Dictionary=frames[last]
 var step:float=(float(finish.temps)-float(begin.temps))/(count*2-1)
 var expanded:Array=[begin.duplicate(true)]
 for i in range(1,count):
  var turn:Dictionary=begin.duplicate(true);turn.temps=float(begin.temps)+(i*2-1)*step;turn.noeud_contour=i-1;turn.cap_contour=i;expanded.append(turn)
  var move:Dictionary=begin.duplicate(true);move.temps=float(begin.temps)+i*2*step;move.noeud_contour=i;move.cap_contour=i;expanded.append(move)
 var stop:Dictionary=finish.duplicate(true);stop.noeud_contour=count-1;stop.erase("cap_contour");expanded.append(stop)
 frames.assign(expanded+frames.slice(last+1));spec.rythme_approche.dernier=expanded.size()-1

static func _inside(point:Vector2,box:Rect2) -> bool:
 return point.x>box.position.x and point.x<box.end.x and point.y>box.position.y and point.y<box.end.y

static func _blocked(a:Vector2,b:Vector2,boxes:Array) -> bool:
 for box:Rect2 in boxes:
  if blocked(a,b,box.position,box.end):return true
 return false

static func route(start:Vector2,end:Vector2,low:Vector2,high:Vector2,obstacles:Array=[]) -> Array[Vector2]:
 var boxes:Array=[Rect2(low,high-low)];boxes.append_array(obstacles)
 var contained:Array=boxes.filter(func(box:Rect2)->bool:return _inside(start,box))
 if not contained.is_empty():
  var exits:Array[Vector2]=[]
  for box:Rect2 in contained:
   exits.append_array([Vector2(box.position.x-.02,start.y),Vector2(box.end.x+.02,start.y),Vector2(start.x,box.position.y-.02),Vector2(start.x,box.end.y+.02)])
   exits.append_array([box.position-Vector2.ONE*.02,box.end+Vector2.ONE*.02,Vector2(box.position.x-.02,box.end.y+.02),Vector2(box.end.x+.02,box.position.y-.02)])
  exits=exits.filter(func(point:Vector2)->bool:
   for box:Rect2 in boxes:
    if _inside(point,box) or (not _inside(start,box) and blocked(start,point,box.position,box.end)):return false
   return true)
  exits.sort_custom(func(a:Vector2,b:Vector2)->bool:return start.distance_squared_to(a)<start.distance_squared_to(b))
  if not exits.is_empty():
   var escaped:=route(exits[0],end,low,high,obstacles)
   if escaped.is_empty():return []
   escaped.push_front(start);return escaped
 var nodes:Array[Vector2]=[start,end]
 for box:Rect2 in boxes:nodes.append_array([box.position-Vector2.ONE*.02,Vector2(box.end.x+.02,box.position.y-.02),box.end+Vector2.ONE*.02,Vector2(box.position.x-.02,box.end.y+.02)])
 var costs:Array[float]=[];costs.resize(nodes.size());costs.fill(INF);costs[0]=0.
 var previous:Array[int]=[];previous.resize(nodes.size());previous.fill(-1)
 var visited:Array[int]=[]
 for turn in nodes.size():
  var current:=-1
  for i in nodes.size():
   if not i in visited and (current<0 or costs[i]<costs[current]):current=i
  if current<0 or is_inf(costs[current]):break
  if current==1:break
  visited.append(current)
  for next in nodes.size():
   if next in visited or next==current or _blocked(nodes[current],nodes[next],boxes):continue
   var cost:=costs[current]+nodes[current].distance_to(nodes[next])
   if cost<costs[next]:costs[next]=cost;previous[next]=current
 var path:Array[Vector2]=[end];var at:=previous[1]
 while at>=0:path.push_front(nodes[at]);at=previous[at]
 if path.size()==1:return []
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
