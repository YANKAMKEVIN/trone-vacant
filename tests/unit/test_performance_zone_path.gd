extends GutTest
const Path=preload("res://game/story/performance_zone_path.gd")
func test_routes_from_both_sides_and_behind_keep_every_segment_outside_the_patient_and_mother():
 var low:=Vector2(82.35,69.4);var high:=Vector2(83.95,71.7);var end:=Vector2(84.05,70.55)
 for start:Vector2 in [Vector2(84.6,71.8),Vector2(81,70),Vector2(83,68),Vector2(83,73)]:
  var route:=Path.route(start,end,low,high)
  assert_eq(route.front(),start);assert_eq(route.back(),end);assert_lte(route.size(),4)
  for i in range(1,route.size()):assert_false(Path.blocked(route[i-1],route[i],low,high),"aucune coupe à travers le lit ou la mère")
func test_direct_route_does_not_add_a_detour():
 var route:=Path.route(Vector2(85,72),Vector2(84.05,70.55),Vector2(82.35,69.4),Vector2(83.95,71.7))
 assert_eq(route,[Vector2(85,72),Vector2(84.05,70.55)])
func test_waypoints_and_headings_follow_the_route_without_changing_later_gestures():
 var frames:Array=[]
 for i in 8:frames.append({"position":[84.05,70.55],"yaw":90,"noeud_contour":mini(i/2,3)})
 frames[0].position=[81,70];frames[0].erase("noeud_contour")
 for pair:Array in [[1,1],[2,1],[3,2],[4,2],[5,3],[6,3]]:frames[pair[0]]["cap_contour"]=pair[1]
 frames.append({"position":[84.05,70.55],"yaw":90,"pose":"canalise"})
 var spec:={"contourne_zone":{"centre":[83.15,70.55],"taille":[1.6,2.3]}}
 Path.prepare(spec,frames)
 assert_eq(frames.back(),{"position":[84.05,70.55],"yaw":90,"pose":"canalise"})
 for pair:Array in [[1,2],[3,4],[5,6]]:
  var from:Dictionary=frames[pair[0]];var to:Dictionary=frames[pair[1]]
  var motion:=Vector2(to.position[0]-from.position[0],to.position[1]-from.position[1])
  if motion.length()<.01:continue
  var forward:=Vector2(-sin(deg_to_rad(from.yaw)),-cos(deg_to_rad(from.yaw)))
  assert_gt(forward.dot(motion.normalized()),.999)

func test_an_arrival_inside_the_safety_margin_walks_out_without_teleporting():
 var low:=Vector2(82.35,69.4);var high:=Vector2(83.95,71.7);var start:=Vector2(82.6,70.55)
 var route:=Path.route(start,Vector2(84.05,70.55),low,high)
 assert_eq(route.front(),start);assert_lt(route[1].distance_to(start),.3);assert_lte(route.size(),5)
 for i in range(2,route.size()):assert_false(Path.blocked(route[i-1],route[i],low,high))
