## Atelier de calibration ; les assertions de qualité restent dans test_fleuve_bank_fall.gd.
extends GutTest
const Ground=preload("res://tests/helpers/skin_ground_probe.gd")
var previous_flags:Dictionary
var previous_reduced:bool
func before_each():
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
func test_export_support_points_for_calibration_only():
 var state:=Boot.debug_state("chapitre9_region")
 state.flags["ch9.etape"]="embuscade";state.moment="nuit"
 state.position=Vector3(-97.4,1.4,73.9);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story.runner=null
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_08_embuscade"),state.flags)
 place.story.cast.refresh()
 ScenePerformance.play(place.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var model:CharacterModel=take.actors.pa_eboa.model
 var probe=load("res://tools/animation/rive_pa_eboa/support_capture_probe.gd").new();probe.model=model;probe.place=place;model.skeleton.add_child(probe)
 var rows:Array=[]
 var probes:Array=[]
 for index in 21:
  var at:float=minf(5.2,2.75+index*.125)
  take.time=at;take._apply(at);await wait_process_frames(3)
  probe.requested=true;await wait_process_frames(2)
  rows.append({"time":at,"model":model.model_path,"result":probe.result.duplicate(true)})
 FileAccess.open("/private/tmp/fleuve-support-"+OS.get_environment("TV_QA_TIER")+".json",FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();place.free();await wait_process_frames(4)
