extends GutTest
const Fixture=preload("res://tests/helpers/ekok_wounded_fixture.gd")
const Probe=preload("res://tests/helpers/skin_contact_probe.gd")
const Gap=preload("res://tests/helpers/skin_surface_gap.gd")
const Distance=preload("res://tests/helpers/skin_mesh_distance.gd")
const Cross=preload("res://tests/helpers/skin_intersections.gd")
const Clock=preload("res://game/story/performance_approach_timing.gd")
var names:Dictionary
var reduced:bool
func before_each():
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():HeroNames.flags=names;Settings.values.switches["mouvements_reduits"]=reduced
func test_the_caption_prepares_a_real_care_then_the_black_hides_the_exploration_camera():
 var d:=await Fixture.create(self);var party:=d.host.state.party.to_dict().duplicate(true)
 d.play(Fixture.SCENE);assert_eq(str(d.runner.current().get("texte","")),Fixture.CAPTION)
 d._next();var take:=Fixture.take(d);assert_not_null(take)
 if take==null:return
 assert_eq(str(take.actors.camp_blesse.model.id),"jeune_ekok")
 take.time=float(take.spec.duree)-.001;take._process(.002)
 assert_true(d.card.visible);assert_gte(d.card.modulate.a,.999,"le carton masque immédiatement le retour de caméra")
 assert_true(d.staging.camera.current);assert_eq(str(d.staging.shot.get("plan","")),"large")
 assert_eq(str(d.staging.shot.get("qui","")),"sika");assert_true(d.staging._external_cut,"la première rumeur garde une coupe franche")
 assert_eq(d.host.state.party.to_dict(),party)
 assert_eq(str(d.host.state.flags.get("ch8.etape","")),"camp")
 assert_almost_eq((StagingCast.find(d.place,d.cast,"camp_blesse").body as Node3D).position.x,112.9,.001)
 assert_eq(str(d.host.state.flags.get(ScenePerformance.TABLEAU_FLAG,{}).get("prise","")),Fixture.CARE,"les témoins restent tenus pendant les répliques")
 await Fixture.finish(self,d)
func test_four_arrivals_keep_a_bounded_route_around_the_offered_hand():
 for start:Vector2 in [Vector2(111.7,-23.3),Vector2(112.6,-22.6),Vector2(114.7,-20.3),Vector2(113.8,-19.9)]:
  var d:=await Fixture.create(self,start);Fixture.begin(d);var take:=Fixture.take(d);assert_not_null(take)
  if take==null:continue
  assert_false(bool(take.spec.get("_contour_indisponible",false)))
  var frames:Array=take.spec.heros.sika
  for i in range(1,int(take.spec.rythme_approche.dernier)+1):
   var a:=Vector2(frames[i-1].position[0],frames[i-1].position[1]);var b:=Vector2(frames[i].position[0],frames[i].position[1])
   var seconds:float=float(frames[i].temps)-float(frames[i-1].temps)
   assert_lte(1.5*a.distance_to(b)/seconds,1.401)
   assert_false(preload("res://game/story/performance_zone_path.gd").blocked(a,b,Vector2(113.475,-21.925),Vector2(114.125,-21.275)),"départ "+str(start)+" : "+str(a)+" → "+str(b))
  Fixture.settle(d);await Fixture.finish(self,d)
func test_skin_contacts_clear_the_other_hand_before_release():
 var d:=await Fixture.create(self);Fixture.begin(d);var take:=Fixture.take(d);assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var hand:=Probe.new();hand.model=take.hero.model;hand.side="Right";take.hero.model.skeleton.add_child(hand)
 var patient:=Probe.new();patient.model=take.actors.camp_blesse.model;patient.side="Left";take.actors.camp_blesse.model.skeleton.add_child(patient)
 for at:float in [3.,3.4,4.1,5.,6.3,6.8,7.4,8.3]:
  take._apply(Clock.at(take.spec,at));hand.requested=true;patient.requested=true
  await wait_process_frames(3)
  assert_false(hand.points.is_empty());assert_false(patient.points.is_empty())
  var target:Vector3=take.hero.pose._target(take.hero.pose.contacts.Right)
  var forward:=Gap.measure(hand,patient,target,Vector3.UP)
  var reverse:=Gap.measure(patient,hand,target,Vector3.DOWN)
  var surface:=Distance.measure(hand,patient,minf(float(forward.minimum),float(reverse.minimum)))
  assert_eq(int(Cross.measure(hand,patient,.001).crossings),0,"pas de traversée de peau à "+str(at))
  if at>=4.1 and at<=6.3:assert_lte(float(surface.minimum),.006,"léger contact de surface, pas seulement poignets convergents")
  if at>=7.4:assert_gt(float(surface.minimum),.03,"le retrait précède la libération de l'IK")
 take.settle();await Fixture.finish(self,d)
func test_old_rumour_keeps_its_anchor_without_replaying_the_care_and_clears_the_patient():
 var d:=await Fixture.create(self)
 d.host.state.flags[StoryRunner.RESUME_FLAG]=Fixture.rumour_checkpoint(d)
 d.play(Fixture.SCENE);await wait_process_frames(4)
 assert_eq(str(d.runner.current().get("dit","")),"piroguier");assert_eq(d.host.state.moment,"nuit")
 var held:=Fixture.take(d);assert_not_null(held)
 if held!=null:assert_false(held.playing,"la reprise restaure le résultat, pas une nouvelle animation")
 assert_almost_eq((StagingCast.find(d.place,d.cast,"camp_blesse").body as Node3D).position.x,112.9,.001)
 await Fixture.finish(self,d)
func test_skip_and_reduced_motion_keep_the_canonical_caption_and_outcome():
 for motion:bool in [false,true]:
  Settings.values.switches["mouvements_reduits"]=motion
  var d:=await Fixture.create(self);Fixture.begin(d);Fixture.settle(d)
  assert_true(d.log.entries.any(func(entry:Dictionary)->bool:return str(entry.get("texte",""))==Fixture.CAPTION))
  await Fixture.finish(self,d)
func test_non_3d_keeps_its_caption_and_has_no_new_care_or_hour():
 var d:=await Fixture.create(self);d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host
 d.play(Fixture.SCENE);assert_eq(str(d.runner.current().get("texte","")),Fixture.CAPTION)
 d._next();assert_null(Fixture.take(d));assert_eq(d.host.state.moment,"jour")
 await Fixture.finish(self,d)

func test_witnesses_wait_through_the_night_card_and_release_at_the_end():
 var d:=await Fixture.create(self);d.play(Fixture.SCENE)
 await wait_physics_frames(240)
 d._next();var take:=Fixture.take(d);assert_not_null(take)
 if take==null:return
 take.settle();var held:Array=[]
 for who:String in ["ndeye","coumba"]:
  assert_true(take.actors.has(who))
  if take.actors.has(who):held.append({"body":take.actors[who].body,"position":take.actors[who].body.global_position,"pose":take.actors[who].pose.get_instance_id()})
 await wait_physics_frames(240)
 for entry:Dictionary in held:
  assert_lte((entry.body as Node3D).global_position.distance_to(entry.position),.005,"un témoin ne rejoint pas Sika dans le plan du carton")
 await Fixture.finish(self,d)
 for entry:Dictionary in held:assert_false(is_instance_id_valid(int(entry.pose)),"pose libérée en fin de scène")
