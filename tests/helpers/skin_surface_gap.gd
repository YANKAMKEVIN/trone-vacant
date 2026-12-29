extends RefCounted
## Contrôle indépendant : distance des sommets skinnés aux vrais triangles du partenaire.

static func measure(hand: Node, receiver: Node, target: Vector3, normal: Vector3, triangle_normals: Array = []) -> Dictionary:
 var candidates: Array = []
 var outward: Array[Vector3]=[]
 for index in receiver.triangles.size():
  var triangle: Array=receiver.triangles[index]
  if closest(target,triangle[0],triangle[1],triangle[2]).distance_squared_to(target)<.0576:
   candidates.append(triangle)
   outward.append(triangle_normals[index] if triangle_normals.size()==receiver.triangles.size() else normal.normalized())
 var result := {"minimum":INF,"signed_minimum":INF,"palm_minimum":INF,"palm_contacts":0,"triangles":candidates.size()}
 var patches := {}
 for i in hand.points.size():
  var sample: Vector3 = hand.points[i]
  var distance := INF
  var nearest := Vector3.ZERO
  var nearest_normal:=normal.normalized()
  for index in candidates.size():
   var triangle: Array=candidates[index]
   var point := closest(sample,triangle[0],triangle[1],triangle[2])
   var squared := sample.distance_squared_to(point)
   if squared<distance:
    distance=squared
    nearest=point
    nearest_normal=outward[index]
  var gap := sqrt(distance)
  result.minimum=minf(result.minimum,gap)
  var signed:=nearest_normal.dot(sample-nearest)
  if signed<result.signed_minimum:
   result.signed_minimum=signed
   result.worst_group=hand.groups[i]
   result.worst_point=str(sample)
   result.worst_surface=str(nearest)
  if str(hand.groups[i]).ends_with(str(hand.side)+"Hand"):
   result.palm_minimum=minf(result.palm_minimum,gap)
   if gap<=.012:patches[sample.snapped(Vector3.ONE*.001)]=true
 result.palm_contacts=patches.size()
 return result


static func _segment(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
 var edge := b-a
 return a+edge*clampf((p-a).dot(edge)/maxf(edge.length_squared(),1e-14),0.,1.)


static func closest(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
 var ab := b-a
 var ac := c-a
 var ap := p-a
 var aa := ab.dot(ab)
 var bb := ab.dot(ac)
 var cc := ac.dot(ac)
 var denominator := aa*cc-bb*bb
 if absf(denominator)>1e-14:
  var x := (cc*ap.dot(ab)-bb*ap.dot(ac))/denominator
  var y := (aa*ap.dot(ac)-bb*ap.dot(ab))/denominator
  if x>=0. and y>=0. and x+y<=1.:return a+ab*x+ac*y
 var result := _segment(p,a,b)
 for point: Vector3 in [_segment(p,b,c),_segment(p,c,a)]:
  if p.distance_squared_to(point)<p.distance_squared_to(result):result=point
 return result
