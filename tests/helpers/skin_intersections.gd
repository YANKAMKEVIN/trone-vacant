extends RefCounted
## Intersections d’arêtes réelles ; la distance signée à un patch ouvert ne définit pas son intérieur.
static func measure(hand: Node, receiver: Node, margin: float=.003) -> Dictionary:
 var faces:=PackedVector3Array()
 for triangle: Array in receiver.triangles:
  for point: Vector3 in triangle:faces.append(point)
 var mesh:=TriangleMesh.new()
 if not mesh.create_from_faces(faces):return {"error":"mesh vide","edges":0,"crossings":-1}
 var seen: Dictionary={};var crossings: Array=[];var maximum_depth:=0.
 for triangle: Array in hand.triangles:
  for pair: Array in [[0,1],[1,2],[2,0]]:
   var a: Vector3=triangle[pair[0]];var b: Vector3=triangle[pair[1]]
   if a.distance_to(b)<margin*2.:continue
   var first:=str(a.snapped(Vector3.ONE*.000001));var second:=str(b.snapped(Vector3.ONE*.000001))
   var key:=first+second if first<second else second+first
   if seen.has(key):continue
   seen[key]=true
   var hit:=mesh.intersect_segment(a,b)
   if hit.is_empty():hit=mesh.intersect_segment(b,a)
   if hit.is_empty():continue
   var point: Vector3=hit.position
   if minf(a.distance_to(point),b.distance_to(point))<=margin:continue
   var normal:Vector3=hit.get("normal",Vector3.ZERO)
   var depth:=minf(absf((a-point).dot(normal)),absf((b-point).dot(normal)))
   maximum_depth=maxf(maximum_depth,depth)
   crossings.append({"a":str(a),"b":str(b),"position":str(point),"edge_plane_depth":depth})
 return {"error":"","edges":seen.size(),"crossings":crossings.size(),"max_edge_plane_depth":maximum_depth,"examples":crossings.slice(0,4)}
