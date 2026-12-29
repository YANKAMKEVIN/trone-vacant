extends RefCounted
## Arbre exact : les boîtes éliminent seulement les triangles qui ne peuvent pas être plus proches.
static func build(triangles: Array) -> Dictionary:
 var rows: Array=[]
 for index in triangles.size():
  var triangle: Array=triangles[index]
  var low: Vector3=(triangle[0] as Vector3).min(triangle[1]).min(triangle[2])
  var high: Vector3=(triangle[0] as Vector3).max(triangle[1]).max(triangle[2])
  rows.append({"index":index,"low":low,"high":high,"center":(low+high)*.5})
 return _branch(rows)

static func _branch(rows: Array) -> Dictionary:
 if rows.is_empty():return {}
 var low: Vector3=rows[0].low
 var high: Vector3=rows[0].high
 for row: Dictionary in rows:
  low=low.min(row.low)
  high=high.max(row.high)
 var node:={"low":low,"high":high}
 if rows.size()<=16:
  node.rows=rows
 else:
  var axis: int=(high-low).max_axis_index()
  rows.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return a.center[axis]<b.center[axis])
  var half:=rows.size()/2
  node.left=_branch(rows.slice(0,half))
  node.right=_branch(rows.slice(half))
 return node

static func _distance(point: Vector3, node: Dictionary) -> float:
 return point.distance_squared_to(point.clamp(node.low,node.high))

static func nearest(point: Vector3, tree: Dictionary, triangles: Array, best: Dictionary={}) -> Dictionary:
 if best.is_empty():best={"distance":INF,"index":-1,"point":Vector3.ZERO}
 if tree.is_empty() or _distance(point,tree)>float(best.distance):return best
 if tree.has("rows"):
  for row: Dictionary in tree.rows:
   if _distance(point,row)>float(best.distance):continue
   var triangle: Array=triangles[int(row.index)]
   var candidate: Vector3=closest(point,triangle[0],triangle[1],triangle[2])
   var squared:=point.distance_squared_to(candidate)
   if squared<float(best.distance) or (squared==float(best.distance) and int(row.index)<int(best.index)):
    best={"distance":squared,"index":int(row.index),"point":candidate}
 else:
  var a: Dictionary=tree.left
  var b: Dictionary=tree.right
  if _distance(point,b)<_distance(point,a):
   a=tree.right
   b=tree.left
  best=nearest(point,a,triangles,best)
  best=nearest(point,b,triangles,best)
 return best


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
