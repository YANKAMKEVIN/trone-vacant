extends GutTest
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
const Closest=preload("res://tests/helpers/triangle_nearest.gd")
const Clock=preload("res://game/story/performance_approach_timing.gd")
const Cross=preload("res://tests/helpers/skin_intersections.gd")
var names:Dictionary
var reduced:bool
var tier:String
var overrides:Dictionary
func before_each():
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true)
 if not OS.get_environment("TV_QA_TIER").is_empty():Graphics.setup(OS.get_environment("TV_QA_TIER"))
 Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=names;Settings.values.set_switch("mouvements_reduits",reduced)
 Graphics.tier=tier;Graphics.overrides=overrides
func _place(start:Vector2=Vector2(109.8,78.8),prepared:bool=true) -> Place:
 var state:=Boot.debug_state("chapitre4_region")
 state.flags.merge({"ch4.etape":"fievre_kossa","recit.ch4_03_kossa":true,"deblocage.voie.soin":true},true)
 state.position=Vector3(start.x,0,start.y);state.position.y=RoomLayout.load_place(state.place).ground_y(start.x,start.y)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch4_03_malade_2"),state.flags)
 if prepared:await ScenePerformance.play(place.story,"kossa_adjo_ecoute",true)
 return place
func _take(place:Place,key:String="kossa_soin_adjo") -> ScenePerformance:
 ScenePerformance.play(place.story,key)
 for child:Node in place.get_children():
  if child is ScenePerformance and child.id==key:child.set_process(false);return child
 return null
func test_real_palm_skin_touches_without_crossing_including_approach_and_release():
 var place:=await _place();var take:=_take(place);assert_not_null(take)
 if take==null:return
 var body:=StagingCast.find(place,place.story.cast,"adjo");var pairs:Array=[]
 for side:String in ["Left","Right"]:
  var hand:=Surface.new();hand.model=place.player.model;hand.side=side;place.player.model.skeleton.add_child(hand)
  var target:=Surface.new();target.model=body.model;target.side="Right" if side=="Left" else "Left";body.skeleton.add_child(target)
  pairs.append({"side":side,"hand":hand,"target":target})
 for cue:float in [4.3,4.55,4.65,4.75,4.85,4.95,5.05,5.2,6.3,6.8,7.,7.25,7.45,7.7,7.9,8.1,8.3,8.5]:
  var at:=Clock.at(take.spec,cue)
  take._apply(at);await wait_process_frames(4)
  for pair:Dictionary in pairs:pair.hand.requested=true;pair.target.requested=true
  await wait_process_frames(3)
  for pair:Dictionary in pairs:
   assert_gt(pair.hand.points.size(),100);assert_gt(pair.target.points.size(),100)
   assert_lt(float(pair.hand.rest_error),.001);assert_eq(int(pair.hand.missing_bindings),0)
   var forward:=Cross.measure(pair.hand,pair.target);var reverse:=Cross.measure(pair.target,pair.hand)
   assert_eq(int(forward.crossings),0,"peau de Sika hors de la main d’Adjo à "+str(at))
   assert_eq(int(reverse.crossings),0,"peau d’Adjo hors de la main de Sika à "+str(at))
   if cue>=5.2 and cue<=7.7:
    var tree:=Closest.build(pair.target.triangles);var gap:=INF
    for i in pair.hand.points.size():
     if str(pair.hand.groups[i]).ends_with("Hand"):
      gap=minf(gap,sqrt(float(Closest.nearest(pair.hand.points[i],tree,pair.target.triangles).distance)))
    assert_between(gap,.0005,.008,"contact de vraie peau de paume, pas seulement du bout des doigts")
    assert_lt(float(take.hero.pose.last_contact_error[pair.side]),.008,"portée anatomique respectée")
    print("ADJO_PALM ",at," ",pair.side," peau ",gap," croisements ",forward.crossings,"/",reverse.crossings)
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_the_approach_avoids_the_patient_from_both_sides_and_behind():
 for start:Vector2 in [Vector2(109.8,78.8),Vector2(113.2,79.8),Vector2(110.8,81.4)]:
  var place:=await _place(start);var take:=_take(place);assert_not_null(take)
  if take==null:return
  var patient:=Surface.new();patient.model=take.actors.adjo.model;patient.region="Spine";take.actors.adjo.model.skeleton.add_child(patient)
  var hero:=Surface.new();hero.model=place.player.model;hero.region="Spine";place.player.model.skeleton.add_child(hero)
  for cue:float in [0.,.4,.8,1.05,1.4,1.8,2.05,2.3,2.6,2.85,3.2,3.6,3.95]:
   var at:=Clock.at(take.spec,cue)
   take._apply(at);await wait_process_frames(4)
   patient.requested=true;hero.requested=true;await wait_process_frames(3)
   assert_gt(patient.points.size(),100);assert_gt(hero.points.size(),100)
   assert_eq(int(Cross.measure(hero,patient).crossings),0,"aucune traversée à l’approche "+str(start)+" / "+str(at))
   assert_eq(int(Cross.measure(patient,hero).crossings),0)
  take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_witnesses_walk_to_their_observation_places_without_crossing_the_other_bodies():
 var place:=await _place(Vector2(109.8,78.8),false);var take:=_take(place,"kossa_adjo_ecoute")
 assert_not_null(take)
 if take==null:return
 var bodies:Dictionary={}
 for who:String in ["adjo","ndeye","tano"]:
  var probe:=Surface.new();probe.model=take.actors[who].model;probe.region="Spine";take.actors[who].model.skeleton.add_child(probe);bodies[who]=probe
 var hero:=Surface.new();hero.model=place.player.model;hero.region="Spine";place.player.model.skeleton.add_child(hero);bodies.sika=hero
 for at:float in [0.,.3,.6,.9,1.2,1.5,1.8,2.1,2.35]:
  take._apply(at);await wait_process_frames(4)
  for body:Node in bodies.values():body.requested=true
  await wait_process_frames(3)
  for pair:Array in [["ndeye","sika"],["ndeye","adjo"],["tano","sika"],["tano","adjo"],["tano","ndeye"]]:
   assert_eq(int(Cross.measure(bodies[pair[0]],bodies[pair[1]]).crossings),0,"installation "+str(pair)+" / "+str(at))
   assert_eq(int(Cross.measure(bodies[pair[1]],bodies[pair[0]]).crossings),0)
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_walking_follows_the_actual_motion_without_backward_steps_or_excessive_speed():
 for start:Vector2 in [Vector2(109.8,78.8),Vector2(113.2,79.8),Vector2(110.8,81.4)]:
  var place:=await _place(start);var take:=_take(place)
  for cue:float in [.4,1.4,2.3,3.2]:
   var at:=Clock.at(take.spec,cue)
   take._apply(at-.01);var before:=place.player.position
   take._apply(at+.01);var after:=place.player.position
   take._apply(at);var motion:=after-before;motion.y=0
   if motion.length()>.001:
    var forward:=Vector3(-sin(place.player.facing),0,-cos(place.player.facing))
    assert_gt(forward.dot(motion.normalized()),.98,"le corps suit le pas, pas de demi-tour au milieu")
    assert_lte(motion.length()/.02,1.63,"vitesse de marche crédible depuis "+str(start))
  take.settle();place.story._end(false);place.free();await wait_process_frames(3)
