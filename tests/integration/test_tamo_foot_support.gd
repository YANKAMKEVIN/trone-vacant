extends GutTest
## Les os de pied étaient au-dessus du sol, mais pas les vraies surfaces d’appui.
const Probe := preload("res://tests/helpers/foot_support_probe.gd")
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
func after_each() -> void:
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced

func test_played_care_has_real_support_under_both_peoples_feet() -> void:
 await _feet("played")
func test_skipped_care_has_real_support_under_both_peoples_feet() -> void:
 await _feet("skip")
func test_reduced_care_has_real_support_under_both_peoples_feet() -> void:
 await _feet("reduced")
func test_restored_care_has_real_support_under_both_peoples_feet() -> void:
 await _feet("restore")

func _feet(mode: String) -> void:
 Settings.values.switches["mouvements_reduits"]=mode=="reduced"
 var place:=await _create_place()
 var state:=place.state
 if mode=="restore":
  state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":place.story.runner.scene.id,"prise":"tamo_soin"}
  ScenePerformance.restore(place.story,place.story.runner.scene.id)
 else:await ScenePerformance.play(place.story,"tamo_soin",mode=="skip")
 var take: ScenePerformance
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id=="tamo_soin":take=child
 assert_not_null(take)
 if take==null:place.free();return
 await wait_physics_frames(8)
 var probes: Array=[]
 for who: String in ["sika","tamo"]:
  var probe:=Probe.new()
  probe.model=place.player.model if who=="sika" else take.actors.tamo.model
  probe.texture_path="res://assets/personnages/alma_adulte/alma_adulte_0.jpg" if who=="sika" else "res://assets/personnages/variantes/tamo.jpg"
  probe.place=place;probe.model.skeleton.add_child(probe);probes.append(probe);probe.requested=true
 await wait_physics_frames(3)
 assert_eq(int(probes[0].result.frame),int(probes[1].result.frame),"deux corps contrôlés sur la même image")
 for index in probes.size():
  var report: Dictionary=probes[index].result
  assert_eq(str(report.error),"")
  assert_eq(int(report.missing_bindings),0)
  assert_lt(float(report.rest_error),.001,"repère de déformation vérifié")
  for side: String in ["Left","Right"]:
   var foot: Dictionary=report.sides[side]
   assert_gt(int(foot.vertices),20,"vrais sommets bruns des pieds, pas la robe ni une origine d’os")
   assert_gte(float(foot.minimum),-.003,"pas de pied enfoncé dans le sol")
   assert_lt(float(foot.minimum),.012,"appui à moins de 12 mm du vrai sol")
   assert_gte(int(foot.contacts),3,"petite surface d’appui, doublons UV exclus")
  print("TAMO_FOOT_SUPPORT ",mode," ",index," ",JSON.stringify(report))
 for side: String in ["Left","Right"]:
  assert_lt(float((take.hero.pose as PerformancePose).last_contact_error.get(side,INF)),.04,"les mains atteignent toujours les côtes")
 take.settle();place.story._end(false);place.free()
 await wait_process_frames(2)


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

func _probes(place: Place,take: ScenePerformance) -> Array:
 var result: Array=[]
 for who: String in ["sika","tamo"]:
  var probe:=Probe.new()
  probe.model=place.player.model if who=="sika" else take.actors.tamo.model
  probe.texture_path="res://assets/personnages/alma_adulte/alma_adulte_0.jpg" if who=="sika" else "res://assets/personnages/variantes/tamo.jpg"
  probe.place=place;probe.model.skeleton.add_child(probe);result.append(probe)
 return result

func _capture(take: ScenePerformance,probes: Array,at: float) -> void:
 take._apply(at)
 await wait_physics_frames(3)
 for probe: Node in probes:probe.requested=true
 await wait_physics_frames(3)

func test_the_whole_descent_and_recovery_keep_shoes_out_of_the_ground() -> void:
 Settings.values.switches["mouvements_reduits"]=false
 var place:=await _create_place()
 ScenePerformance.play(place.story,"tamo_soin")
 var take:=_take(place,"tamo_soin");take.set_process(false)
 var probes:=_probes(place,take)
 for phase: String in ["soin","releve"]:
  var times: Array=[.72,.93,1.17,1.36,1.47,2.0]
  if phase=="releve":
   take.settle();ScenePerformance.play(place.story,"tamo_relever")
   take=_take(place,"tamo_relever");take.set_process(false)
   for probe: Node in probes:probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
   times=[.84,1.12,1.44,1.76,2.13,2.48,2.91,3.14]
  for at: float in times:
   await _capture(take,probes,at)
   assert_eq(int(probes[0].result.frame),int(probes[1].result.frame))
   for probe: Node in probes:
    assert_eq(int(probe.result.missing_bindings),0)
    assert_lt(float(probe.result.rest_error),.001)
    for side: String in ["Left","Right"]:
     assert_gt(int(probe.result.sides[side].vertices),20)
     assert_gte(float(probe.result.sides[side].minimum),-.003,phase+" "+str(at)+" : toute la vraie chaussure reste hors du sol")
 take.settle();place.story._end(false);place.free()
 await wait_process_frames(2)

func _bounds(triangles: Array) -> AABB:
 var box:=AABB(triangles[0][0],Vector3.ZERO)
 for triangle: Array in triangles:
  for point: Vector3 in triangle:box=box.expand(point)
 return box

func test_sika_keeps_her_hands_clear_of_the_real_head_before_reaching_the_wound() -> void:
 Settings.values.switches["mouvements_reduits"]=false
 var place:=await _create_place()
 ScenePerformance.play(place.story,"tamo_soin")
 var take:=_take(place,"tamo_soin");take.set_process(false)
 var head:=preload("res://tests/helpers/skin_contact_probe.gd").new()
 head.model=take.actors.tamo.model;head.region="Head";head.triangle_region="Head"
 head.model.skeleton.add_child(head)
 var probes: Array=[head]
 for side: String in ["Left","Right"]:
  var hand:=preload("res://tests/helpers/skin_contact_probe.gd").new()
  hand.model=place.player.model;hand.side=side;hand.model.skeleton.add_child(hand);probes.append(hand)
 for at: float in [.82,1.05,1.28,1.48]:
  await _capture(take,probes,at)
  assert_gt(head.triangles.size(),100,"la vraie tête, pas son origine osseuse")
  if head.triangles.is_empty():continue
  var head_box:=_bounds(head.triangles)
  for index in [1,2]:
   var hand: Node=probes[index]
   assert_gt(hand.triangles.size(),50)
   if hand.triangles.is_empty():continue
   assert_eq(hand.frame,head.frame)
   assert_false(_bounds(hand.triangles).grow(.015).intersects(head_box),"enveloppes des vrais meshes disjointes pendant la descente")
 take.settle();place.story._end(false);place.free()
 await wait_process_frames(2)
