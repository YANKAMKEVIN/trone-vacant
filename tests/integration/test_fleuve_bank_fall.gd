extends GutTest
const Ground=preload("res://tests/helpers/skin_ground_probe.gd")
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
func before_each():
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
func _place()->Place:
 var state:=Boot.debug_state("chapitre9_region")
 state.flags["ch9.etape"]="embuscade";state.moment="nuit"
 state.position=Vector3(-97.4,1.4,73.9);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_08_embuscade"),state.flags)
 place.story.cast.refresh()
 return place
func _take(place:Place,restore:=false)->ScenePerformance:
 ScenePerformance.play(place.story,"rive_perche",restore)
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 return take
func test_the_real_torso_and_head_do_not_sink_during_the_bank_fall():
 var place:=await _place();var take:=_take(place)
 if take==null:return
 take.set_process(false)
 var model:CharacterModel=take.actors.pa_eboa.model
 var clip:=model.player.get_animation(CombatClips.LIBRARY+"/"+CombatClips.clip_of("chute"))
 var ending:Dictionary=take._sample(take.spec.acteurs.pa_eboa,float(take.spec.duree)-.001)
 assert_gte(float(ending.clip_time)*float(ending.clip_speed),clip.length-.02,"la chute atteint sa fin avant la réplique, sans saut forcé à sa dernière image")
 var probes:Array=[]
 for region:String in ["Spine","Head"]:
  var probe:=Ground.new();probe.model=model;probe.place=place;probe.region=region
  model.skeleton.add_child(probe);probes.append(probe)
 for index in 21:
  var at:float=minf(5.2,2.75+index*.125)
  take.time=at;take._apply(at);await wait_process_frames(3)
  for probe:Node in probes:
   assert_gt(probe.vertices,0,"la vraie peau est mesurée")
   assert_gte(probe.minimum,-.02,"%s à %.2f : peau au-dessus de la berge"%[probe.region,at])
 take.settle();place.free();await wait_process_frames(4)
func test_skip_reduced_motion_and_restored_tableau_keep_the_supported_body_and_state():
 for mode:String in ["skip","reduced","restore"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduced"
  var place:=await _place();var party:=place.state.party.to_dict().duplicate(true)
  var flags:Dictionary=place.state.flags.duplicate(true);flags.erase(ScenePerformance.TABLEAU_FLAG)
  var take:=_take(place,mode=="restore")
  if take==null:return
  if mode=="skip":take.settle()
  assert_false(take.playing,mode+" : pas de nouvelle animation après la pose finale")
  var probes:Array=[]
  for region:String in ["Spine","Head"]:
   var probe:=Ground.new();probe.model=take.actors.pa_eboa.model;probe.place=place;probe.region=region
   probe.model.skeleton.add_child(probe);probes.append(probe)
  await wait_process_frames(3)
  for probe:Node in probes:
   assert_gt(probe.vertices,0);assert_gte(probe.minimum,-.02,mode+" : vraie peau soutenue")
  assert_eq(place.state.party.to_dict(),party,mode+" : aucune récompense ni statistique modifiée")
  var after:Dictionary=place.state.flags.duplicate(true);after.erase(ScenePerformance.TABLEAU_FLAG)
  assert_eq(after,flags,mode+" : aucune conséquence narrative ajoutée par la prise")
  place.free();await wait_process_frames(4)
