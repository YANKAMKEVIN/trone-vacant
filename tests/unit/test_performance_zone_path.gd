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

func test_a_standing_witness_is_an_obstacle_from_several_arrivals():
 var low:=Vector2(-.5,-1.);var high:=Vector2(.5,1.)
 var obstacles:Array=[Rect2(-1.4,-.6,.6,1.2),Rect2(.8,.3,.7,.7)]
 for start:Vector2 in [Vector2(-2,-1.5),Vector2(2,1.5),Vector2(0,-2)]:
  var end:=Vector2(-.7,1.4);var route:=Path.route(start,end,low,high,obstacles)
  assert_eq(route.front(),start);assert_eq(route.back(),end)
  for i in range(1,route.size()):
   assert_false(Path.blocked(route[i-1],route[i],low,high))
   for box:Rect2 in obstacles:assert_false(Path.blocked(route[i-1],route[i],box.position,box.end))
func _authored(start:Vector2,end:Vector2) -> Array:
 var frames:Array=[]
 for i in 10:frames.append({"temps":i*.35,"position":[end.x,end.y],"yaw":90,"noeud_contour":mini(int(i/2),4)})
 frames[0].position=[start.x,start.y]
 frames.append({"temps":5.,"position":[end.x,end.y],"yaw":90,"pose":"soin"})
 return frames
func test_the_last_care_step_is_kept_separate_from_the_safety_margin():
 var frames:=_authored(Vector2(-2,0),Vector2(-.8,.7));var gesture:Dictionary=frames.back().duplicate(true)
 var spec:={"contourne_zone":{"centre":[0,0],"taille":[2,2],"arrivee":[-1.2,.7]},"rythme_approche":{"dernier":9}}
 Path.prepare(spec,frames)
 assert_lt(Vector2(frames[9].position[0],frames[9].position[1]).distance_to(Vector2(-1.2,.7)),.00001);assert_eq(frames.back(),gesture)
func test_longer_routes_add_turns_without_truncating_the_path_or_later_gesture():
 var frames:=_authored(Vector2(-1,0),Vector2(9,0));var gesture:Dictionary=frames.back().duplicate(true)
 var boxes:Array=[Rect2(2,0,1,5),Rect2(4,-5,1,5),Rect2(6,0,1,5)]
 var spec:={"contourne_zone":{"centre":[.5,0],"taille":[1,2]},"_obstacles_contour":boxes,"rythme_approche":{"dernier":9}}
 var route:=Path.route(Vector2(-1,0),Vector2(9,0),Vector2(0,-1),Vector2(1,1),boxes)
 assert_gt(route.size(),5)
 Path.prepare(spec,frames);var last:int=spec.rythme_approche.dernier
 assert_gt(last,9);assert_almost_eq(float(frames[last].temps),3.15,.00001)
 assert_eq(frames[last].position,[9.,0.]);assert_eq(frames.back(),gesture)
 for i in range(1,route.size()):
  assert_false(Path.blocked(route[i-1],route[i],Vector2(0,-1),Vector2(1,1)))
  for box:Rect2 in boxes:assert_false(Path.blocked(route[i-1],route[i],box.position,box.end))
func test_an_occupied_destination_never_becomes_a_fake_clear_direct_route():
 var start:=Vector2(-2,0);var goal:=Vector2(.2,0)
 assert_true(Path.route(start,goal,Vector2(-.5,-1),Vector2(.5,1)).is_empty())
 var frames:=_authored(start,goal);var spec:={"contourne_zone":{"centre":[0,0],"taille":[1,2]},"rythme_approche":{"dernier":9}}
 Path.prepare(spec,frames);assert_true(bool(spec.get("_contour_indisponible",false)))
 for frame:Dictionary in frames:assert_lt(Vector2(frame.position[0],frame.position[1]).distance_to(start),.00001,"aucun passage à travers l’obstacle pour rejoindre une cible occupée")
