extends GutTest
## Le tissu réel et les chaussures doivent rester hors du terrain, morphs inclus.
const Probe := preload("res://tests/helpers/lower_body_surface_probe.gd")
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
func after_each() -> void:
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced

func test_played_robe_keeps_its_surface_above_the_ground() -> void:await _held("played")
func test_skipped_robe_keeps_its_surface_above_the_ground() -> void:await _held("skip")
func test_reduced_robe_keeps_its_surface_above_the_ground() -> void:await _held("reduced")
func test_restored_robe_keeps_its_surface_above_the_ground() -> void:await _held("restore")

func _held(mode: String) -> void:
 Settings.values.switches["mouvements_reduits"]=mode=="reduced"
 var place:=await _create_place()
 if mode=="restore":
  place.state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":place.story.runner.scene.id,"prise":"tamo_soin"}
  ScenePerformance.restore(place.story,place.story.runner.scene.id)
 else:await ScenePerformance.play(place.story,"tamo_soin",mode=="skip")
 var take:=_take(place,"tamo_soin")
 assert_not_null(take)
 if take==null:place.free();return
 var probe:=_probe(place)
 var report:=await _sample(take,probe,4.4)
 _valid(report,"soin tenu "+mode)
 assert_false((report.active_shapes as Dictionary).is_empty(),"correctif de tissu actif seulement pendant le soin")
 take.settle();place.story._end(false)
 await wait_process_frames(4)
 for mesh: MeshInstance3D in place.player.model.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh==null:continue
  for index in mesh.mesh.get_blend_shape_count():
   if str(mesh.mesh.get_blend_shape_name(index)).begins_with("RobeTamo_"):
    assert_almost_eq(mesh.get_blend_shape_value(index),0.,.000001,"tissu libéré après la prise")
 place.free();await wait_process_frames(2)

func _probe(place: Place) -> Node:
 var probe:=Probe.new();probe.model=place.player.model;probe.place=place
 place.player.model.skeleton.add_child(probe)
 return probe

func _sample(take: ScenePerformance,probe: Node,at: float) -> Dictionary:
 take._apply(at);await wait_physics_frames(3)
 probe.requested=true;await wait_physics_frames(3)
 return probe.result

func _valid(report: Dictionary,label: String) -> void:
 assert_gt(int(report.vertices),2000,"tout le bas du corps est mesuré sans filtrage de couleur")
 assert_eq(int(report.missing_bindings),0)
 assert_lt(float(report.rest_error),.001)
 assert_gte(float(report.minimum),-.003,label+" : tissu et chaussures hors du terrain")
 assert_lte((report.active_shapes as Dictionary).size(),2,"deux correctifs actifs au maximum")

func test_intermediate_cloth_shapes_stay_clear_during_descent_and_recovery() -> void:
 Settings.values.switches["mouvements_reduits"]=false
 var place:=await _create_place()
 ScenePerformance.play(place.story,"tamo_soin")
 var take:=_take(place,"tamo_soin");take.set_process(false)
 var probe:=_probe(place)
 for phase: String in ["soin","releve"]:
  var times: Array=[.71,.87,1.01,1.13,1.24,1.32,1.42,1.47,1.5,2.0]
  if phase=="releve":
   take.settle();ScenePerformance.play(place.story,"tamo_relever")
   take=_take(place,"tamo_relever");take.set_process(false)
   probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
   times=[.7,1.34,1.39,1.49,1.65,1.83,1.95,2.08,2.41,2.74,3.07,3.2]
  for at: float in times:_valid(await _sample(take,probe,at),phase+" "+str(at))
 take.settle();place.story._end(false);place.free();await wait_process_frames(2)

func _create_place() -> Place:
 var state:=Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"]="vallee"
 state.flags["recit.ch10_03_tribut"]=true
 state.flags["deblocage.voie.soin"]=true
 state.position=Vector3(112.5,0,50.5)
 state.position.y=RoomLayout.load_place(state.place).ground_y(112.5,50.5)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=true
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch10_03_tamo"),state.flags)
 return place

func _take(place: Place,id: String) -> ScenePerformance:
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id==id:return child
 return null

