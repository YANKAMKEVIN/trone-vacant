extends "res://tests/integration/test_etonde_oath.gd"
func test_portrait_framing_keeps_the_hero_out():
 var previous_size:=get_window().size;get_window().size=Vector2i(960,540);await wait_process_frames(2)
 for arrival:Vector2 in [Vector2(-5,2),Vector2(-4.7,1.9),Vector2(-4,2.05),Vector2(-2.3,.1),Vector2(-6.3,1.5),Vector2(-3.7,1.5),Vector2(-5,-.7)]:
  var place:=await _place("jure",arrival);var take:=_take(place);take.set_process(false)
  var skin=load("res://tests/helpers/skin_contact_probe.gd").new();skin.model=place.player.model;skin.visible_only=true;place.player.model.skeleton.add_child(skin)
  var faces:Array=[]
  for at:float in [3.1,4.2,5.3,6.]:
   take._apply(at);await wait_process_frames(2)
   var pose:PerformancePose=take.actors.etonde.pose
   skin.requested=true;await wait_process_frames(2);assert_false(skin.requested);assert_gt(skin.triangles.size(),100);assert_lt(skin.rest_error,.0001);assert_eq(skin.missing_bindings,0)
   faces=skin.triangles.duplicate()
   _visible_without_hero(take.camera,take.hero.pose,[pose.last_face,pose.last_points.LeftLeg,pose.last_points.RightLeg],faces)
  var insert:Dictionary=take.spec.inserts.serment;var lens:=Camera3D.new();place.add_child(lens)
  lens.position=take._world(insert.de);lens.fov=float(insert.champ);lens.look_at(take._world(insert.point));await wait_process_frames(2)
  var pose:PerformancePose=take.actors.etonde.pose
  _visible_without_hero(lens,take.hero.pose,[pose.last_face],faces)
  var size:=place.get_viewport().get_visible_rect().size
  assert_almost_eq(size.x/size.y,16./9.,.001,"format de portrait 960×540")
  assert_true(preload("res://game/story/performance_group_frame.gd").contains(lens.global_position,lens.global_position-lens.global_basis.z,lens.fov,size.x/size.y,[pose.last_face]),"visage au-dessus du vrai panneau")
  print("PORTRAIT_VIEWPORT ",size," ARRIVAL ",arrival)
  var foreground_vertices:=0
  for triangle:Array in faces:
   for point:Vector3 in triangle:
    if lens.is_position_behind(point):continue
    var pixel:=lens.unproject_position(point)
    if pixel.x>=0. and pixel.x<size.x and pixel.y>=0. and pixel.y<size.y*.72:foreground_vertices+=1
  assert_eq(foreground_vertices,0,"pas de fragment du héros au bord du portrait")
  await _end(place)
 get_window().size=previous_size
