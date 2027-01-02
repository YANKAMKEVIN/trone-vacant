extends GutTest
const Fixture=preload("res://tests/helpers/ekok_fixture.gd")
const Probe=preload("res://tests/helpers/skin_contact_probe.gd")
const Gap=preload("res://tests/helpers/skin_surface_gap.gd")
var names:Dictionary
var reduced:bool
func before_each():
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 HeroNames.flags=names;Settings.values.switches["mouvements_reduits"]=reduced
func test_shown_care_reaches_the_child_line_before_the_province_and_keeps_history():
 var d:=await Fixture.create(self);var party:=d.host.state.party.to_dict().duplicate(true);Fixture.start(d)
 var take:=Fixture.take(d);assert_not_null(take)
 if take==null:return
 take.time=float(take.spec.duree)-.001;take._process(.002);await wait_process_frames(3)
 assert_eq(str(d.runner.current().get("dit","")),"enfant_ekok")
 assert_false(bool(d.host.state.flags.get("province.foret_racines",false)))
 assert_eq(d.host.state.party.to_dict(),party)
 assert_true(d.log.entries.any(func(entry:Dictionary)->bool:return str(entry.get("texte",""))==Fixture.CAPTION))
 assert_eq(str(d.staging.shot.get("objet","")),"enfant_soigne")
 assert_true(take.hero.is_empty());assert_true(take.actors.has("mere_ekok"),"les témoins restent posés jusqu'à la fin du dialogue")
 if take.objects.has("lueur_enfant"):assert_lte(take.objects.lueur_enfant.node.get_node("Lueur").light_energy,.001)
 await Fixture.finish(self,d)
func test_skip_and_reduced_motion_keep_the_unseen_caption_and_the_canonical_outcome():
 for reduced_motion:bool in [false,true]:
  Settings.values.switches["mouvements_reduits"]=reduced_motion
  var d:=await Fixture.create(self);Fixture.start(d);var take:=Fixture.take(d)
  assert_not_null(take)
  if take!=null and take.playing:take.settle()
  assert_eq(str(d.runner.current().get("texte","")),Fixture.CAPTION)
  assert_false(bool(d.host.state.flags.get("province.foret_racines",false)))
  await Fixture.finish(self,d)
func test_non_3d_keeps_the_existing_caption_and_progression():
 var d:=await Fixture.create(self);d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host;Fixture.start(d)
 assert_null(Fixture.take(d));assert_eq(str(d.runner.current().get("texte","")),Fixture.CAPTION)
 await Fixture.finish(self,d)
func test_old_index_resume_keeps_the_unseen_caption_without_replaying_the_new_care():
 var d:=await Fixture.create(self)
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":Fixture.SCENE,"index":1,"cinematique":false}
 d.play(Fixture.SCENE)
 assert_eq(str(d.runner.current().get("texte","")),Fixture.CAPTION)
 var restored:=Fixture.take(d);assert_not_null(restored)
 if restored!=null:assert_false(restored.playing,"seul le tableau final est rétabli")
 await Fixture.finish(self,d)
func test_new_checkpoint_restores_the_child_frame_without_repeating_the_gesture_or_effects():
 var first:=await Fixture.create(self);Fixture.start(first);var take:=Fixture.take(first)
 assert_not_null(take)
 if take==null:return
 take.time=float(take.spec.duree)-.001;take._process(.002)
 var flags:=first.host.state.flags.duplicate(true)
 flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(first.runner.scene,first.runner.index,false)
 first._end(false);first.place.queue_free();await wait_process_frames(4)
 var d:=await Fixture.create(self);d.host.state.flags.merge(flags,true);d.play(Fixture.SCENE);await wait_process_frames(4)
 var restored:=Fixture.take(d);assert_not_null(restored)
 if restored!=null:assert_false(restored.playing)
 assert_eq(str(d.runner.current().get("dit","")),"enfant_ekok")
 assert_false(bool(d.host.state.flags.get("province.foret_racines",false)))
 await Fixture.finish(self,d)
func test_four_real_arrivals_walk_around_the_child_and_mother_with_bounded_speed():
 for start:Vector2 in [Vector2(-4,9),Vector2(-6.3,9),Vector2(-8.5,10.4),Vector2(-6.8,12.4)]:
  var d:=await Fixture.create(self,start);Fixture.start(d);var take:=Fixture.take(d);assert_not_null(take)
  if take==null:continue
  assert_false(bool(take.spec.get("_contour_indisponible",false)))
  var frames:Array=take.spec.heros.sika
  var boxes:Array=[Rect2(Vector2(-6.9,10.3),Vector2(.6,.6))]
  boxes.append_array(take.spec.get("_obstacles_contour",[]))
  for i in range(1,int(take.spec.rythme_approche.dernier)+1):
   var a:=Vector2(frames[i-1].position[0],frames[i-1].position[1]);var b:=Vector2(frames[i].position[0],frames[i].position[1])
   var duration:float=float(frames[i].temps)-float(frames[i-1].temps)
   assert_lte(1.5*a.distance_to(b)/duration,1.401,"marche adaptée à la distance réelle")
   for box:Rect2 in boxes:
    assert_false(preload("res://game/story/performance_zone_path.gd").blocked(a,b,box.position,box.end),"le trajet contourne les corps présents")
  take.settle();await Fixture.finish(self,d)
func test_companions_after_four_seconds_of_dialogue_leave_the_care_and_child_camera_clear():
 for start:Vector2 in [Vector2(-4,9),Vector2(-6.3,9),Vector2(-8.5,10.4),Vector2(-6.8,12.4)]:
  var d:=await Fixture.create(self,start);d.play(Fixture.SCENE)
  await wait_physics_frames(240)
  d._next();var take:=Fixture.take(d);assert_not_null(take)
  if take==null:return
  take.set_process(false)
  var clock=preload("res://game/story/performance_approach_timing.gd")
  take._apply(clock.at(take.spec,5.4));await wait_process_frames(4)
  var target:Vector3=take.hero.pose._target(take.hero.pose.contacts.Left)
  _witness_rays(d,take.camera.global_position,target)
  take.time=float(take.spec.duree)-.001;take._process(.002);await wait_process_frames(4)
  assert_eq(str(d.runner.current().get("dit","")),"enfant_ekok")
  _witness_rays(d,d.staging.camera.global_position,target)
  var held:Array=take.actors.values().map(func(actor:Dictionary)->int:return actor.pose.get_instance_id())
  await Fixture.finish(self,d)
  for identity:int in held:assert_false(is_instance_id_valid(identity),"aucune pose de témoin après la scène")
func _witness_rays(d:StoryDirector,eye:Vector3,target:Vector3):
 for who:String in ["coumba","ndeye"]:
  var witness:=StagingCast.find(d.place,d.cast,who)
  if witness.is_empty():continue
  var face:=StagingCast.face_of(witness,1.48);var feet:Vector3=witness.frame.global_position
  for center:Vector3 in [face,feet.lerp(face,.58)]:
   assert_gt(eye.distance_to(center),.45,"la caméra reste hors du corps de "+who)
   assert_true(Geometry3D.segment_intersects_sphere(eye,target,center,.35).is_empty(),"le témoin ne masque pas les mains ni l'enfant")
func test_the_real_hands_clear_the_head_and_each_other_through_the_whole_care():
 var d:=await Fixture.create(self);Fixture.start(d);var take:=Fixture.take(d);assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var receiver:=Probe.new();receiver.model=take.actors.enfant_ekok.model;receiver.region="Head";receiver.triangle_region="Head";receiver.model.skeleton.add_child(receiver)
 var hands:Array=[]
 for side:String in ["Left","Right"]:
  var hand:=Probe.new();hand.side=side;hand.model=take.hero.model;hand.model.skeleton.add_child(hand);hands.append(hand)
 var clock=preload("res://game/story/performance_approach_timing.gd")
 for frame in range(24,68):
  var at:=clock.at(take.spec,float(frame)/8.)
  take._apply(at);await wait_process_frames(3);receiver.requested=true
  for hand:Node in hands:hand.requested=true
  await wait_process_frames(3)
  for hand:Node in hands:
   var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(hand,receiver)
   assert_eq(int(crossings.crossings),0,"pas de traversée du front à "+str(at)+" "+hand.side)
  assert_eq(int(preload("res://tests/helpers/skin_intersections.gd").measure(hands[0],hands[1]).crossings),0,"les mains ne se traversent pas")
  assert_lt(float(take.hero.pose.last_foot_error),.006,"appuis conservés à "+str(at))
 take._apply(clock.at(take.spec,5.4));await wait_process_frames(3);receiver.requested=true
 for hand:Node in hands:hand.requested=true
 await wait_process_frames(3)
 for hand:Node in hands:
  var binding:Dictionary=take.hero.pose.contacts[hand.side]
  var gap:=Gap.measure(hand,receiver,take.hero.pose._target(binding),binding.normale)
  assert_lt(float(gap.minimum),.008,"la vraie peau des doigts touche le front")
  assert_lt(hand.rest_error,.001);assert_eq(hand.missing_bindings,0)
 take.settle();await Fixture.finish(self,d)
