extends GutTest
## Approche, contact et retrait sur les vrais maillages ; le visage ne se ferme qu’après la pose.
const SurfaceProbe := preload("res://tests/helpers/skin_contact_probe.gd")
const Feet := preload("res://tests/helpers/foot_support_probe.gd")
const Gap := preload("res://tests/helpers/skin_surface_gap.gd")
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each() -> void:
 HeroNames.flags=names;Settings.values.switches["mouvements_reduits"]=reduced

func _place() -> Place:
 var state:=Boot.debug_state("chapitre14_palais_region")
 state.place="salle_du_trone";state.flags["ch14.palais"]="duel";state.position=Vector3(-1.35,0,1)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);add_child_autofree(place);place.shots_enabled=true
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_physics_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_04_duel"),state.flags)
 place.story.cast.refresh()
 await ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
 return place

func _take(place: Place,id: String) -> ScenePerformance:
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id==id:return child
 return null

func _face_probe(face: FaceLife) -> Node:
 var probe:=preload("res://tests/helpers/skin_uv_probe.gd").new()
 probe.mesh=face.mesh
 var material:=face.mesh.get_surface_override_material(0) as ShaderMaterial
 for side: String in ["oeil_g","oeil_d"]:
  var mark: Vector4=material.get_shader_parameter(side)
  probe.uvs.append(Vector2((mark.x+mark.y)*.5,mark.z))
 face.skeleton.add_child(probe)
 return probe

func _sample(take: ScenePerformance,probes: Array,at: float) -> void:
 take._apply(at);await wait_process_frames(3)
 for probe: Node in probes:probe.requested=true
 for index in 8:
  await wait_process_frames(1)
  if not (probes[0] as Node).requested and not (probes[1] as Node).requested and not (probes[2] as Node).requested:break
 assert_false((probes[1] as Node).requested,"la sonde de chaussures a bien observé un traitement du squelette")

func test_the_real_approach_and_recovery_keep_support_and_clear_the_face() -> void:
 var place:=await _place()
 ScenePerformance.play(place.story,"essomba_yeux_fermes")
 var take:=_take(place,"essomba_yeux_fermes");take.set_process(false)
 var model: CharacterModel=take.actors.akissi.model
 var hand:=SurfaceProbe.new();hand.model=model;hand.side="Left";model.skeleton.add_child(hand)
 var export_feet:=OS.get_environment("TV_QA_FOOT_DUMP")
 var feet: Node=Feet.new() if export_feet.is_empty() else load("res://tools/animation/akissi_mains/foot_capture_probe.gd").new()
 feet.model=model;feet.place=place
 feet.texture_path="res://assets/personnages/akissi/akissi_0.jpg";model.skeleton.add_child(feet)
 var face:=FaceLife.of(take.actors.essomba.model)
 var eyes:=_face_probe(face)
 var reports: Array=[]
 var foot_reports: Array=[]
 var initial_lids:=float(take.lids_before.get("essomba",0.))
 for phase: String in ["fermeture","retrait"]:
  var times: Array=[.25,.55,.75,1.35,1.75,1.85,2.05,2.25,2.75]
  for i in range(1,37):times.append(float(i)/10.)
  times.sort()
  if phase=="retrait":
   take.settle();ScenePerformance.play(place.story,"essomba_recueillement")
   take=_take(place,"essomba_recueillement");take.set_process(false)
   for probe: Node in [hand,feet]:probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
   times=[.05,.15,.35,.65]
   for i in range(1,33):times.append(float(i)/10.)
   times.sort()
  for at: float in times:
   await _sample(take,[hand,feet,eyes],at)
   assert_false(feet.result.is_empty(),"mesure de chaussures réellement produite")
   if feet.result.is_empty():continue
   foot_reports.append({"phase":phase,"time":at,"feet":feet.result.duplicate(true)})
   assert_eq(feet.result.error,"")
   assert_eq(feet.result.missing_bindings,0)
   assert_lt(float(feet.result.rest_error),.001)
   for side: String in ["Left","Right"]:
    assert_gt(int(feet.result.sides[side].vertices),20)
    assert_gte(float(feet.result.sides[side].minimum),-.008,"vraie chaussure hors du sol pendant "+phase+" "+str(at))
   if phase=="fermeture" and at<.55:
    assert_eq(str(model.player.current_animation),str(model.entry.clips.walk),"vraie marche avant de poser les genoux")
   if phase=="fermeture" and at<2.05:assert_almost_eq(face.closed_lids,initial_lids,.00001,"les yeux conservent leur état hérité jusqu’au contact")
   if phase=="fermeture" and at==2.25:
    assert_gt(face.closed_lids,0.);assert_lt(face.closed_lids,1.,"fermeture progressive sous les doigts")
   if phase=="retrait" or at>=2.75:assert_almost_eq(face.closed_lids,1.,.00001)
   if (phase=="fermeture" and at>=1.85) or (phase=="retrait" and at<=.8):
    assert_eq(hand.frame,eyes.frame)
    var middle: Vector3=(eyes.points[0]+eyes.points[1])*.5
    var normal: Vector3=(eyes.normals[0]+eyes.normals[1]).normalized()
    var report:=Gap.measure(hand,eyes,middle,normal,eyes.triangle_normals)
    reports.append({"phase":phase,"time":at,"signed":report.signed_minimum,"minimum":report.minimum})
    assert_gte(float(report.signed_minimum),-.003,"pas de main dans le visage pendant "+phase+" "+str(at))
 var minima:={"Left":INF,"Right":INF}
 for row: Dictionary in foot_reports:
  for side: String in minima:minima[side]=minf(float(minima[side]),float(row.feet.sides[side].minimum))
 print("AKISSI_MOTION_SUPPORT ",JSON.stringify({"instants":foot_reports.size(),"minimum_m":minima}))
 var output:=OS.get_environment("TV_QA_MOTION_REPORT")
 if not output.is_empty():FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify({"chaussures":foot_reports,"main_visage":reports},"  "))
 print("AKISSI_MOTION_SURFACES ",JSON.stringify(reports))
 if not export_feet.is_empty():FileAccess.open(export_feet,FileAccess.WRITE).store_string(JSON.stringify(foot_reports,"  "))
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
