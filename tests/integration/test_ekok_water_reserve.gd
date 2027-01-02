extends GutTest
const Fixture=preload("res://tests/helpers/ekok_fixture.gd")
var names:Dictionary
var viewport_before:Vector2i
func before_each():
 names=HeroNames.flags;viewport_before=get_viewport().size
func after_each():
 HeroNames.flags=names;get_viewport().size=viewport_before
func _visible_reserve(d:StoryDirector):
 var lens:=d.staging.camera
 assert_almost_eq(d.staging._glide,0.0,.001,"insert immédiat, sans traverser les maisons")
 assert_eq(str(d.staging.shot.get("objet","")),"jarres_gardees")
 for i in range(1,4):
  var jar:=d.place.find_child("jarre_eau_"+str(i),true,false) as Node3D
  assert_not_null(jar)
  if jar==null:continue
  assert_almost_eq(jar.global_position.y,d.place.layout.ground_y(jar.position.x,jar.position.z),.005)
  _above_panel(lens,jar.global_position+Vector3.UP*.65)
 for i in range(1,3):
  var soldier:=StagingCast.find(d.place,d.cast,"garde_eau_"+str(i))
  assert_false(soldier.is_empty())
  if soldier.is_empty():continue
  assert_eq(str(soldier.body.get_meta("arme_combat","")),"lance")
  assert_not_null(soldier.body.find_child("Arme_lance",true,false),"arme liée au squelette, pas une simple donnée")
  var spear:=soldier.body.find_child("Arme_lance",true,false) as Node3D
  if spear!=null:assert_gt(spear.global_basis.y.normalized().dot(Vector3.UP),.8,"lance levée pendant la surveillance")
  var stance:=soldier.model.skeleton.find_child("Geste",true,false) as WorkPose
  assert_not_null(stance)
  if stance!=null:assert_eq(stance.gesture,"garder_reserve","les gardes ne lâchent pas leur posture pendant le dialogue")
  _above_panel(lens,StagingCast.face_of(soldier,1.48))
  assert_gt((soldier.model.model as Node3D).global_basis.z.normalized().dot(Vector3.RIGHT),.8,"les gardes surveillent le village à l'est")
func _above_panel(lens:Camera3D,point:Vector3):
 assert_false(lens.is_position_behind(point))
 var uv:=lens.unproject_position(point)/get_viewport().get_visible_rect().size
 assert_between(uv.x,.04,.96);assert_between(uv.y,.04,.72,"le vrai panneau reste en dessous du sujet")
func _wait_shot(d:StoryDirector):
 for i in 240:
  if d.staging._glide<=0 or d.staging._glide_t>=d.staging._glide:break
  await wait_physics_frames(1)
 assert_true(d.staging._glide<=0 or d.staging._glide_t>=d.staging._glide,"transition réellement terminée")
 await wait_physics_frames(2)
func test_care_ends_on_three_jars_and_two_armed_guards_without_changing_outcome():
 get_viewport().size=Vector2i(1170,540)
 var d:=await Fixture.create(self);Fixture.start(d);var take:=Fixture.take(d)
 assert_not_null(take)
 if take!=null:take.settle()
 for i in 4:
  if str(d.runner.current().get("texte","")).begins_with("(Près des jarres"):break
  d._next();await wait_process_frames(3)
 await _wait_shot(d);_visible_reserve(d)
 assert_false(bool(d.host.state.flags.get("indice.foret_racines.jarres_gardees",false)))
 await Fixture.finish(self,d)
func test_old_index_resume_on_the_water_clue_restores_its_frame_and_awards_the_same_clue():
 get_viewport().size=Vector2i(960,540)
 var d:=await Fixture.create(self)
 d.host.state.flags.merge({"ch8.pas":8,"ch8.etape":"nuit"},true);d.cast.refresh()
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":"ch8_indice_jarres","index":0,"cinematique":false}
 d.play("ch8_indice_jarres");await _wait_shot(d);_visible_reserve(d)
 assert_false(bool(d.host.state.flags.get("indice.foret_racines.jarres_gardees",false)))
 d._next();await wait_process_frames(4);assert_null(d.runner)
 assert_true(bool(d.host.state.flags.get("indice.foret_racines.jarres_gardees",false)))
 d.host.state.flags["ch8.source"]="liberee";d.cast.refresh()
 for i in range(1,3):assert_true(StagingCast.find(d.place,d.cast,"garde_eau_"+str(i)).is_empty())
 d.place.queue_free();await wait_process_frames(4)
func test_reserve_leaves_the_existing_walking_route_open():
 var layout:=RoomLayout.load_place("foret_region");var route:=BotRoute.load_route("foret_region")
 var spots:Array=[]
 for prop:Dictionary in layout.data.props:
  if str(prop.id).begins_with("jarre_eau_"):spots.append([Vector2(prop.position[0],prop.position[2]),.8])
 for actor:Dictionary in StoryCatalog.actors("foret_region"):
  if str(actor.id).begins_with("garde_eau_"):spots.append([Vector2(actor.position[0],actor.position[1]),.65])
 assert_eq(spots.size(),5)
 for item:Array in spots:
  var closest:=INF
  for i in range(1,route.waypoints.size()):
   var near:=Geometry2D.get_closest_point_to_segment(item[0],route.waypoints[i-1],route.waypoints[i])
   closest=minf(closest,(item[0] as Vector2).distance_to(near))
  assert_gt(closest,float(item[1]),"aucune nouvelle jarre ou garde sur le trajet existant")
 for group:Dictionary in layout.data.semis_region:
  if not str(group.piece) in ["fougere","taro","racine_terre","champignons"]:continue
  for item:Array in spots.slice(0,3):
   var near:=INF
   for point:Array in group.points:near=minf(near,(item[0] as Vector2).distance_to(Vector2(point[0],point[1])))
   assert_gte(near,1.65,"aucun semis dans les jarres")
func test_two_dimensional_clue_keeps_its_caption_and_effect():
 var d:=await Fixture.create(self);d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host
 d.host.state.flags.merge({"ch8.pas":8,"ch8.etape":"nuit"},true)
 d.play("ch8_indice_jarres");assert_eq(str(d.runner.current().get("dit","")),"sika")
 assert_true(str(d.runner.current().get("texte","")).begins_with("(Deux hommes armés"))
 d._next();await wait_process_frames(4);assert_null(d.runner)
 assert_true(bool(d.host.state.flags.get("indice.foret_racines.jarres_gardees",false)))
 d.place.queue_free();await wait_process_frames(4)
