extends GutTest
const Support=preload("res://tools/animation/rive_pa_eboa/support_capture_probe.gd")
const Phase=preload("res://game/story/performance_resume_phase.gd")
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
func before_each():
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
func _place(branch:String="jure",arrival:Vector2=Vector2(-5,2))->Place:
 var state:=Boot.debug_state("chapitre9_region");state.flags["ch9.etape"]="serment"
 state.flags["recit.ch9_12_funerailles"]=true;state.flags["serment.grand_fleuve"]=branch
 state.position=Vector3(arrival.x,0,arrival.y);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_12_serment"),state.flags);place.story.cast.refresh()
 return place
func _take(place:Place,key:String="fleuve_serment_etonde",instant:bool=false)->ScenePerformance:
 ScenePerformance.play(place.story,key,instant)
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id==key:return node
 return null
func _probe(take:ScenePerformance)->Node:
 var model:CharacterModel=take.actors.etonde.model
 var probe=Support.new();probe.model=model;probe.place=take.place
 var faces:=PackedVector3Array()
 for mesh:MeshInstance3D in take.place.get_node("Salle/Batisses/terrasse_coeur/Piece").find_children("*","MeshInstance3D",true,false):
  if mesh.mesh!=null:
   for point:Vector3 in mesh.mesh.get_faces():faces.append(mesh.global_transform*point)
 probe.ground_mesh=TriangleMesh.new();assert_true(probe.ground_mesh.create_from_faces(faces))
 model.skeleton.add_child(probe)
 return probe
func _measure(probe:Node)->Dictionary:
 probe.requested=true;await wait_process_frames(2)
 assert_false(probe.requested)
 return probe.result.duplicate(true)
func _end(place:Place):
 place.story._end(false);place.free();await wait_process_frames(4)
func test_real_skin_and_cloth_stay_above_the_floor_during_the_complete_descent():
 var place:=await _place();var take:=_take(place);assert_not_null(take)
 if take==null:return
 take.set_process(false);var probe:=_probe(take);var rows:Array=[]
 for index in 61:
  var at:=float(index)*.1;take.time=at;take._apply(at);await wait_process_frames(2)
  var result:=await _measure(probe)
  assert_gt(int(result.vertices),1000,"mesure des vrais sommets")
  assert_eq(int(result.missing_bindings),0);assert_lt(float(result.rest_error),.0001)
  assert_gte(float(result.minimum),-.003,"peau et tissu soutenus à %.2f"%at)
  rows.append({"time":at,"minimum":result.minimum,"shapes":result.active_shapes})
 var last:=await _measure(probe)
 for name_:String in ["LeftLeg","RightLeg"]:
  var p:Array=last.bones[name_];var point:=Vector3(p[0],p[1],p[2]);var hit:Dictionary=probe.ground_mesh.intersect_segment(point+Vector3.UP*4.,point-Vector3.UP*4.)
  assert_false(hit.is_empty());var height:=float(p[1])-float(hit.position.y)
  assert_between(height,.025,.10,"les genoux réels, pas les seuls pieds, soutiennent le tableau")
 for side:String in ["Left","Right"]:
  var knee:Vector3=take.actors.etonde.pose.last_points[side+"Leg"]
  var foot:Vector3=take.actors.etonde.pose.last_points[side+"Foot"]
  assert_lt(absf(foot.y-knee.y),.035,"le pied replié reste au niveau du genou")
  var low:=INF
  for name_:String in last.group_minima:
   if name_.contains(side+"Foot") or name_.contains(side+"Toe"):low=minf(low,float(last.group_minima[name_]))
  assert_between(low,-.003,.022,"la vraie peau du pied rejoint le sol")
 rows[-1]["appuis_finaux"]={"group_minima":last.group_minima,"support_foot":last.support_foot,"bones":last.bones}
 var out:=OS.get_environment("TV_QA_ETONDE_SUPPORT")
 if not out.is_empty():FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 await _end(place)
func test_skip_reduced_and_restore_keep_the_supported_kneel_without_new_consequences():
 for mode:String in ["skip","reduced","restore"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduced"
  var place:=await _place();var party:=place.state.party.to_dict();var flags:=place.state.flags.duplicate(true);flags.erase(ScenePerformance.TABLEAU_FLAG)
  var take:=_take(place,"fleuve_serment_etonde",mode=="restore");assert_not_null(take)
  if take==null:return
  if mode=="skip":take.settle()
  assert_false(take.playing)
  var probe:=_probe(take);await wait_process_frames(2);var result:=await _measure(probe)
  assert_gte(float(result.minimum),-.003)
  assert_eq(place.state.party.to_dict(),party)
  var after:=place.state.flags.duplicate(true);after.erase(ScenePerformance.TABLEAU_FLAG);assert_eq(after,flags)
  assert_eq(place.player.position.x,-5.);assert_eq(place.player.position.z,2.,"aucun déplacement imposé à Kamé")
  await _end(place)
func test_refusal_stays_standing_and_does_not_inherit_the_kneeling_cloth():
 var place:=await _place("refuse");var take:=_take(place,"fleuve_serment_refus",true)
 assert_not_null(take)
 if take==null:return
 var probe:=_probe(take);await wait_process_frames(2);var result:=await _measure(probe)
 assert_true(result.active_shapes.is_empty());assert_gte(float(result.minimum),-.003)
 var hips:Array=result.bones.Hips
 assert_gt(float(hips[1])-place.layout.ground_y(hips[0],hips[2]),.7,"Étondè conserve une posture debout dans le refus")
 await _end(place)
func test_old_indices_and_late_lines_restore_the_branch_that_was_actually_chosen():
 var scene:=StoryCatalog.shared().scene("ch9_12_serment");var data:=DataFile.load_dict(ScenePerformance.STORY_PATH)
 var original:Dictionary
 for version:Dictionary in DataFile.load_dict(StoryCheckpoint.LEGACY).scenes[scene.id]:
  if str(version.source)=="143ef044":original=version
 assert_false(original.is_empty())
 if original.is_empty():return
 for branch:String in ["jure","refuse"]:
  for i in scene.steps.size():
   var step:Dictionary=scene.steps[i]
   if step.get("dit","") not in ["etonde","ekwalla"]:continue
   if step.get("dit","")=="etonde" and (str(step.texte).begins_with("(À genoux.)")!=(branch=="jure")):continue
   var old_index:int=original.ancres.find(scene.checkpoints[i]);assert_gte(old_index,0)
   var saved:={"scene":scene.id,"index":old_index,"cinematique":false};var flags:={StoryRunner.RESUME_FLAG:saved,"serment.grand_fleuve":branch}
   assert_eq(StoryCheckpoint.resolve(scene,saved,flags),i)
   var runner:=StoryRunner.new(scene,flags,null,true);runner.start();assert_eq(runner.index,i)
   assert_eq(Phase.choose("",data.reprises_phases,runner),"fleuve_serment_etonde" if branch=="jure" else "fleuve_serment_refus","une reprise tardive ne joue pas le refus après un serment accepté")
func test_only_the_chosen_gesture_precedes_its_canonical_line():
 var scene:=StoryCatalog.shared().scene("ch9_12_serment")
 for branch:String in ["jure","refuse"]:
  var runner:=StoryRunner.new(scene,{"serment.grand_fleuve":branch});runner.start();var events:Array=[];var words:Array=[]
  while not runner.finished:
   var step:=runner.current()
   if step.get("evenement","")=="jeu_scene":events.append(step.id)
   if step.get("dit","")=="etonde":words.append(step.texte)
   runner.advance()
  assert_eq(events,["fleuve_serment_etonde" if branch=="jure" else "fleuve_serment_refus"])
  assert_eq(words.size(),1)
  assert_eq(str(words[0]).begins_with("(À genoux.)"),branch=="jure")
func test_real_witnesses_clear_the_speaker_and_cloth_is_released_with_the_pose():
 var place:=await _place();var take:=_take(place);take.set_process(false)
 take._apply(float(take.spec.duree));await wait_process_frames(3)
 var bodies:Array=[];var center:Vector3=take.actors.etonde.body.global_position
 for who:String in take.actors:
  var body:Node3D=take.actors[who].body
  assert_false(bodies.has(body.get_instance_id()));bodies.append(body.get_instance_id())
  if who!="etonde":assert_gt(Vector2(body.global_position.x-center.x,body.global_position.z-center.z).length(),.7)
 var model:CharacterModel=take.actors.etonde.model
 take.settle();take.free();await wait_process_frames(3)
 for mesh:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh==null:continue
  for index in mesh.mesh.get_blend_shape_count():
   if str(mesh.mesh.get_blend_shape_name(index)).begins_with("RobeEtonde_"):assert_almost_eq(mesh.get_blend_shape_value(index),0.,.00001,"aucun pli correctif laissé dans une scène suivante")
 await _end(place)

func test_real_arrival_directions_keep_the_speaker_and_knees_clear_of_the_hero():
 var previous_size:=get_window().size;get_window().size=Vector2i(960,540);await wait_process_frames(2)
 for branch:String in ["jure","refuse"]:
  for arrival:Vector2 in [Vector2(-5,2),Vector2(-4.7,1.9),Vector2(-4,2.05),Vector2(-2.3,.1),Vector2(-6.3,1.5),Vector2(-3.7,1.5),Vector2(-5,-.7)]:
   var place:=await _place(branch,arrival);var take:=_take(place,"fleuve_serment_etonde" if branch=="jure" else "fleuve_serment_refus");take.set_process(false)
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
   var foreground_vertices:=0
   for triangle:Array in faces:
    for point:Vector3 in triangle:
     if lens.is_position_behind(point):continue
     var pixel:=lens.unproject_position(point)
     if pixel.x>=0. and pixel.x<size.x and pixel.y>=0. and pixel.y<size.y*.72:foreground_vertices+=1
   assert_eq(foreground_vertices,0,"pas de fragment du héros au bord du portrait")
   await _end(place)
 get_window().size=previous_size
func _visible_without_hero(lens:Camera3D,hero:PerformancePose,points:Array,faces:Array):
 var packed:=PackedVector3Array()
 for tri:Array in faces:
  for p:Vector3 in tri:packed.append(p)
 var surface:=TriangleMesh.new();assert_true(surface.create_from_faces(packed))
 var size:=lens.get_viewport().get_visible_rect().size
 for point:Vector3 in points:
  assert_false(lens.is_position_behind(point))
  var hit:=surface.intersect_segment(lens.global_position,point)
  if hit.is_empty():hit=surface.intersect_segment(point,lens.global_position)
  assert_true(hit.is_empty(),"la surface réelle du héros ne masque pas l'oratrice")
  var pixel:=lens.unproject_position(point)
  assert_between(pixel.x,size.x*.03,size.x*.97);assert_between(pixel.y,size.y*.03,size.y*.94)
  for pair:Array in [["Hips","Spine2"],["Spine2","Head"],["LeftLeg","LeftFoot"],["RightLeg","RightFoot"]]:
   var nearest:=Geometry3D.get_closest_points_between_segments(lens.global_position,point,hero.last_points[pair[0]],hero.last_points[pair[1]])
   assert_gt(nearest[0].distance_to(nearest[1]),.22,"le corps de Kamé ne masque pas l'oratrice")
func test_entering_the_take_stops_wind_run_and_allows_it_again_after_release():
 var place:=await _place();var model:=place.player.model
 model.rush(true);var before:=model.get_node_or_null("SouffleAlma") as CPUParticles3D
 assert_not_null(before)
 if before==null:return
 assert_true(before.emitting)
 var take:=_take(place);take.set_process(false);await wait_process_frames(2)
 assert_false(model.has_node("SouffleAlma"),"pas de voile de course figé devant le dialogue")
 take.settle();take.free();await wait_process_frames(2)
 model.rush(true);var after:=model.get_node_or_null("SouffleAlma") as CPUParticles3D
 assert_not_null(after)
 if after!=null:assert_true(after.emitting,"la prochaine course garde son effet")
 await _end(place)
