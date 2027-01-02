extends "res://tests/integration/test_etonde_oath.gd"
func test_portrait_grid():
 var previous_size:=get_window().size;get_window().size=Vector2i(960,540);await wait_process_frames(2)
 var rows:Array=[]
 for arrival:Vector2 in [Vector2(-5,2),Vector2(-4.7,1.9),Vector2(-4,2.05),Vector2(-2.3,.1),Vector2(-6.3,1.5),Vector2(-3.7,1.5),Vector2(-5,-.7)]:
  var place:=await _place("jure",arrival);var take:=_take(place);take.set_process(false);take._apply(6.);await wait_process_frames(3)
  var skin=load("res://tests/helpers/skin_contact_probe.gd").new();skin.model=place.player.model;skin.visible_only=true;place.player.model.skeleton.add_child(skin)
  skin.requested=true;await wait_process_frames(3)
  var unique:Dictionary={}
  for triangle:Array in skin.triangles:
   for point:Vector3 in triangle:unique[point]=true
  for values:Array in [[2.25,36,-50],[2.25,32,-50],[1.6,32,-50],[1.4,32,-50],[1.6,28,-50],[1.4,28,-50],[1.4,28,-60],[1.4,30,-60],[1.6,28,-60],[1.6,30,-60],[1.4,32,-60],[2.25,32,-65]]:
   var insert:Dictionary=take.spec.inserts.serment.duplicate(true);insert.axe_relation.distance=values[0];insert.axe_relation.angle_deg=values[2];insert.champ=values[1]
   var body:Node3D=take.actors.etonde.body;body.position.y-=.02
   preload("res://game/story/performance_relation_axis.gd").prepare(place,insert,true)
   body.position.y+=.02
   var lens:=Camera3D.new();place.add_child(lens);lens.position=take._world(insert.de);lens.fov=float(insert.champ);lens.look_at(take._world(insert.point));await wait_process_frames(1)
   var size:=place.get_viewport().get_visible_rect().size;var count:=0
   for point:Vector3 in unique:
    if lens.is_position_behind(point):continue
    var pixel:=lens.unproject_position(point)
    if pixel.x>=0. and pixel.x<size.x and pixel.y>=0. and pixel.y<size.y*.72:count+=1
   var face:Vector3=take.actors.etonde.pose.last_face
   var visible:=preload("res://game/story/performance_group_frame.gd").contains(lens.global_position,lens.global_position-lens.global_basis.z,lens.fov,size.x/size.y,[face])
   rows.append({"arrival":str(arrival),"values":values,"foreground":count,"face":visible})
   lens.free()
  await _end(place)
 get_window().size=previous_size
 FileAccess.open("/private/tmp/etonde-portrait-grid.json",FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
