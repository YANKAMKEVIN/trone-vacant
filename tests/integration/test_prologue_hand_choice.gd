extends GutTest
## Le choix conservé du prologue a un geste propre, sans rester verrouillé jusqu'à la mort.

func test_each_choice_keeps_its_flag_and_plays_only_its_hand() -> void:
 for option:int in 2:
  var runner:=StoryRunner.new(StoryCatalog.shared().scene("prologue_07"),{})
  runner.start()
  for i in 30:
   if runner.current_kind()=="choix":break
   runner.advance()
  var step:=runner.choose(option)
  var who:="nale" if option==0 else "alma"
  assert_eq(str(runner.flags.get("prologue.main","")),who)
  assert_eq(str(step.get("id","")),"kame_main_"+who)
  runner.advance()
  assert_eq(str(runner.current().get("dit","")),"nale","les deux choix rejoignent la transmission de la clé")

func test_hand_reaches_the_real_child_then_releases_control_without_persistent_tableau() -> void:
 var names:=HeroNames.flags
 for who:String in ["nale","alma"]:
  var state:=Boot.debug_state("prologue")
  state.flags.merge({"eclairage":"nuit","recit.prologue_04":true,"recit.prologue_06":true},true)
  state.position=Vector3(0,0,-3)
  ChapterCards.mark_seen(state.flags)
  HeroNames.flags=state.flags
  var place:=Place.create(state)
  add_child_autofree(place)
  place.shots_enabled=true
  place.story.set_process(false)
  place.story.set_physics_process(false)
  await wait_physics_frames(4)
  place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("prologue_07"),state.flags)
  place.player.set_physics_process(true)
  ScenePerformance.play(place.story,"kame_main_"+who)
  var take:=place.get_node("Interpretation") as ScenePerformance
  take.set_process(false)
  take._apply(0.0)
  await wait_process_frames(4)
  take._apply(1.7)
  await wait_process_frames(6)
  var pose:PerformancePose=take.actors[who].pose
  assert_lt(float(pose.last_contact_error.get("Right" if who=="nale" else "Left",INF)),.04,who+": la main rejoint réellement celle de Kamé")
  var own:=PerformanceReach.palm(take.actors[who].model.skeleton,"RightHand" if who=="nale" else "LeftHand")
  var child:=PerformanceReach.palm(place.player.model.skeleton,"RightHand")
  var raw: Array=pose.angles.get("_offset_contact_"+("Right" if who=="nale" else "Left"),[0,0,0])
  var shift:=Vector3(raw[0],raw[1],raw[2])
  assert_lt((own.center as Vector3).distance_to((child.center as Vector3)+shift),.04,who+": le repère rejoint la cible calibrée sur la peau")
  assert_lt((own.basis as Basis).y.dot((child.basis as Basis).y),-.9,who+": les paumes sont face à face")
  assert_lt(pose.last_foot_error,.01)
  assert_eq(take.hero.model,place.player.model)
  assert_false(place.player.is_physics_processing())
  take.settle()
  await wait_process_frames(4)
  assert_false(is_instance_valid(take),"le geste ne lutte pas ensuite contre le tableau de mort")
  assert_false(state.flags.has(ScenePerformance.TABLEAU_FLAG))
  assert_true(place.player.is_physics_processing())
  assert_false(place.player.model.has_meta("garde_pose"))
  place.free()
 HeroNames.flags=names

func test_skip_and_reduced_motion_release_the_short_gesture_at_the_same_position() -> void:
 var names:=HeroNames.flags
 var reduced:=Settings.values.switch("mouvements_reduits")
 for mode:String in ["passe","reduit"]:
  for who:String in ["nale","alma"]:
   Settings.values.set_switch("mouvements_reduits",mode=="reduit")
   var state:=Boot.debug_state("prologue")
   state.flags.merge({"eclairage":"nuit","recit.prologue_04":true,"recit.prologue_06":true},true)
   state.position=Vector3(0,0,-3)
   ChapterCards.mark_seen(state.flags)
   HeroNames.flags=state.flags
   var place:=Place.create(state)
   add_child_autofree(place)
   place.shots_enabled=true
   place.story.set_process(false)
   place.story.set_physics_process(false)
   await wait_physics_frames(3)
   place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("prologue_07"),state.flags)
   place.player.set_physics_process(true)
   ScenePerformance.play(place.story,"kame_main_"+who)
   if mode=="passe":
    var take:=place.get_node("Interpretation") as ScenePerformance
    var touch:=InputEventScreenTouch.new()
    touch.pressed=true
    take._unhandled_input(touch)
   await wait_process_frames(4)
   var expected:=Vector3(-.4,0,-4.62) if who=="nale" else Vector3(.53,0,-3.6)
   assert_lt(Vector2(place.player.position.x-expected.x,place.player.position.z-expected.z).length(),.005,mode+" / "+who+": aucun recul dû aux collisions")
   assert_lt(absf(place.player.position.y-expected.y),.01)
   assert_eq(state.position,expected)
   assert_true(place.player.is_physics_processing())
   assert_false(state.flags.has(ScenePerformance.TABLEAU_FLAG))
   assert_null(place.get_node_or_null("Interpretation"))
   place.free()
 Settings.values.set_switch("mouvements_reduits",reduced)
 HeroNames.flags=names
