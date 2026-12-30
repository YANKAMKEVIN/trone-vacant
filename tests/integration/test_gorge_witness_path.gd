extends GutTest
## Le témoin accourt sans traverser Sika : vrais triangles et distance entre les corps.
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
var flags:Dictionary
var reduced:bool
func before_each():
 flags=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=flags;Settings.values.set_switch("mouvements_reduits",reduced)
func test_tano_runs_around_sika_before_kneeling_by_ndeye() -> void:
 var state:=Boot.debug_state("chapitre3_region");state.flags["ch3.etape"]="gorge"
 state.position=Vector3(-98,0,93);state.position.y=RoomLayout.load_place(state.place).ground_y(-98,93)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),state.flags)
 ScenePerformance.play(place.story,"gorge_dernier_chien")
 var take:ScenePerformance
 for child:Node in place.get_children():
  if child is ScenePerformance and child.id=="gorge_dernier_chien":take=child
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var adult:=Surface.new();adult.model=take.actors.tano.model;adult.region="Spine";take.actors.tano.model.skeleton.add_child(adult)
 var child:=Surface.new();child.model=take.hero.model;child.region="Spine";take.hero.model.skeleton.add_child(child)
 for at:float in [3.4,3.55,3.7,3.85,4.,4.15,4.3,4.45,4.6,4.75,4.9,5.1]:
  take._apply(at);await wait_process_frames(4)
  adult.requested=true;child.requested=true;await wait_process_frames(3)
  var a:Vector3=take.actors.tano.body.global_position;var b:=place.player.global_position
  var distance:=Vector2(a.x,a.z).distance_to(Vector2(b.x,b.z))
  var report:=preload("res://tests/helpers/skin_intersections.gd").measure(adult,child)
  assert_gt(adult.points.size(),100);assert_gt(child.points.size(),100)
  assert_gte(distance,.60,"le témoin contourne le volume de Sika")
  assert_eq(int(report.crossings),0,"aucune traversée des vrais corps pendant la course")
  print("TANO_SIKA_PATH ",at," distance ",distance," crossings ",report.crossings)
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
