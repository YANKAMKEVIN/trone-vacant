extends GutTest
## L’accélération de QA doit retrouver le même point que la recherche exhaustive.
const ClosestTree := preload("res://tests/helpers/triangle_nearest.gd")
const Brute := preload("res://tests/helpers/skin_surface_gap.gd")
func _brute(point: Vector3,triangles: Array) -> Dictionary:
 var result:={"distance":INF,"index":-1,"point":Vector3.ZERO}
 for index in triangles.size():
  var t: Array=triangles[index]
  var near:=Brute.closest(point,t[0],t[1],t[2])
  var distance:=point.distance_squared_to(near)
  if distance<float(result.distance):result={"distance":distance,"index":index,"point":near}
 return result

func test_curved_surfaces_edges_vertices_and_degenerate_triangles_match_exhaustive_search() -> void:
 var triangles: Array=[]
 for z in range(-4,5):
  for x in range(-4,5):
   var a:=Vector3(x*.1,sin(float(x+z))*.02,z*.1)
   var b:=a+Vector3(.1,.013,0)
   var c:=a+Vector3(0,-.007,.1)
   triangles.append([a,b,c])
 triangles.append([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])
 triangles.append([Vector3(-.2,.03,0),Vector3(.2,.03,0),Vector3(.1,.03,0)])
 triangles.append(triangles[0].duplicate())
 var tree:=ClosestTree.build(triangles)
 for index in 180:
  var point:=Vector3(sin(index*1.7)*.53,cos(index*.73)*.19,cos(index*1.31)*.53)
  var expected:=_brute(point,triangles)
  var actual:=ClosestTree.nearest(point,tree,triangles)
  assert_almost_eq(float(actual.distance),float(expected.distance),.0000001)
  assert_lt((actual.point as Vector3).distance_to(expected.point),.00001)

func test_equal_distances_keep_the_first_original_triangle_for_its_normal() -> void:
 var triangles: Array=[]
 for index in 40:
  var offset:=0. if index%7==0 else float(index)
  triangles.append([Vector3(offset,0,0),Vector3(offset+1,0,0),Vector3(offset,0,1)])
 var result:=ClosestTree.nearest(Vector3(.2,.1,.2),ClosestTree.build(triangles),triangles)
 assert_eq(int(result.index),0,"même normale que le premier triangle dans la recherche exhaustive")

func test_empty_input_is_explicitly_missing() -> void:
 var result:=ClosestTree.nearest(Vector3.ZERO,ClosestTree.build([]),[])
 assert_eq(int(result.index),-1)
 assert_eq(float(result.distance),INF)
