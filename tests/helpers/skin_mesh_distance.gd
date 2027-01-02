extends RefCounted
## Complément aux distances sommet-face : deux arêtes peuvent se rapprocher entre leurs sommets.
static func edges(probe:Node)->Array:
 var rows:Array=[];var seen:={}
 for triangle:Array in probe.triangles:
  for pair:Array in [[0,1],[1,2],[2,0]]:
   var a:Vector3=triangle[pair[0]];var b:Vector3=triangle[pair[1]]
   var first:=str(a.snapped(Vector3.ONE*.000001));var second:=str(b.snapped(Vector3.ONE*.000001))
   var key:=first+second if first<second else second+first
   if seen.has(key):continue
   seen[key]=true
   rows.append({"a":a,"b":b,"low":a.min(b),"high":a.max(b)})
 return rows
static func measure(hand:Node,receiver:Node,upper:float)->Dictionary:
 var best:=upper;var result:={"minimum":upper,"via":"sommet-face","pairs":0}
 var left:=edges(hand);var right:=edges(receiver)
 for a:Dictionary in left:
  for b:Dictionary in right:
   var separated:=false
   for axis in 3:
    if maxf(float(a.low[axis])-float(b.high[axis]),float(b.low[axis])-float(a.high[axis]))>best:separated=true;break
   if separated:continue
   var points:=Geometry3D.get_closest_points_between_segments(a.a,a.b,b.a,b.b)
   var distance:=points[0].distance_to(points[1]);result.pairs+=1
   if distance<best:
    best=distance;result.minimum=best;result.via="arete-arete";result.hand=str(points[0]);result.patient=str(points[1])
 return result
