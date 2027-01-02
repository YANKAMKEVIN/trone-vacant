extends GutTest
const Moment=preload("res://game/world/place_moment.gd")
const SceneMoment=preload("res://game/story/scene_moment_3d.gd")
const SCENE="ch8_05_blesses"
var names:Dictionary
func before_each():names=HeroNames.flags
func after_each():HeroNames.flags=names
func _director()->StoryDirector:
 var state:=Boot.debug_state("chapitre8_region")
 state.flags.merge({"region.foret":true,"ch8.etape":"camp","ch8.pas":5},true)
 state.moment="matin";state.position=Vector3(112.6,-2.5,-22.6)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12);assert_null(place.story.runner)
 return place.story
func _finish(d:StoryDirector):
 for i in 30:
  if d.runner==null:break
  if d._waiting_event:await wait_physics_frames(10)
  else:d._next()
 assert_null(d.runner)
 d.place.queue_free();await wait_process_frames(4)
func _core(place:Place)->Array:
 return [place.player.get_instance_id(),place.story.get_instance_id(),place.story.cast.get_instance_id(),
  place.camera_rig.get_instance_id(),place.followers.get_instance_id(),place.get_node("Salle").get_instance_id()]
func test_the_night_changes_under_the_opaque_card_without_moving_or_replacing_the_story_cast():
 var d:=await _director();var ids:=_core(d.place);var party:=d.host.state.party.to_dict().duplicate(true)
 var sky_id:=d.place.sky.get_instance_id()
 d.play(SCENE);d._next()
 preload("res://tests/helpers/ekok_wounded_fixture.gd").settle(d)
 var at:=d.place.player.position
 for i in 240:
  if d.host.state.moment=="nuit":break
  await wait_physics_frames(1)
 assert_eq(d.host.state.moment,"nuit");assert_eq(str(d.place.climate.moment),"nuit")
 assert_true(d.card.visible);assert_gte(d.card.modulate.a,.999,"le changement de ciel reste sous le noir")
 assert_eq(_core(d.place),ids);assert_eq(d.place.player.position,at);assert_eq(d.host.state.party.to_dict(),party)
 assert_ne(d.place.sky.get_instance_id(),sky_id)
 for i in 300:
  if not d._waiting_event:break
  await wait_physics_frames(1)
 assert_eq(str(d.runner.current().get("dit","")),"piroguier")
 assert_eq(str(d.staging.shot.get("qui","")),"piroguier")
 assert_eq(str(d.host.state.flags.get("ch8.etape","")),"camp")
 await _finish(d)
func test_night_and_morning_keep_the_same_geometry_party_flags_and_only_one_sky():
 var d:=await _director();var place:=d.place;var ids:=_core(place)
 var original:=place.climate.duplicate(true);var flags:=place.state.flags.duplicate(true)
 var party:=place.state.party.to_dict().duplicate(true);var at:=place.player.position
 assert_true(Moment.apply(place,"nuit"));var sky_id:=place.sky.get_instance_id()
 assert_true(Moment.apply(place,"nuit"));assert_eq(place.sky.get_instance_id(),sky_id,"idempotent à la reprise")
 assert_eq(place.get_children().filter(func(node:Node)->bool:return node is ClimateSky).size(),1)
 assert_true(Moment.apply(place,"matin"));await wait_process_frames(4)
 assert_eq(place.climate,original);assert_eq(_core(place),ids);assert_eq(place.player.position,at)
 assert_eq(place.state.flags,flags);assert_eq(place.state.party.to_dict(),party)
 assert_eq(place.get_children().filter(func(node:Node)->bool:return node is ClimateSky).size(),1)
 assert_false(Moment.apply(place,"inconnue"));assert_eq(place.climate,original)
 place.queue_free();await wait_process_frames(4)
func test_old_rumour_checkpoint_gets_the_night_before_presenting_the_line():
 var d:=await _director();var ids:=_core(d.place);var hours:Array=[]
 d.line_presented.connect(func(_step:Dictionary):hours.append(str(d.place.climate.moment)))
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":SCENE,"index":3,"cinematique":true}
 d.play(SCENE);await wait_process_frames(4)
 assert_eq(str(d.runner.current().get("dit","")),"piroguier");assert_eq(hours,["nuit"])
 assert_eq(d.host.state.moment,"nuit");assert_eq(_core(d.place),ids)
 var state:=GameState.from_dict(d.host.state.to_dict())
 assert_eq(state.moment,"nuit","l'heure appartient à la sauvegarde, pas seulement au ciel")
 var travel:=RegionStory.redirect({"lieu":"camp_rebelle","position":[0,12.5],"moment":"matin"},state.flags,state.place,state.moment)
 assert_false(bool(travel.get("a_pied",false)),"le matin doit effectivement reconstruire son éclairage")
 await _finish(d)
func test_non_3d_keeps_the_existing_card_and_state():
 var d:=await _director();d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host
 var step:Dictionary=StoryCatalog.shared().scene(SCENE).steps.filter(func(s:Dictionary)->bool:return s.get("evenement","")=="carton")[0]
 assert_false(SceneMoment.callback(d,step).is_valid())
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":SCENE,"index":3,"cinematique":true}
 d.play(SCENE);assert_eq(d.host.state.moment,"matin")
 assert_eq(str(d.runner.current().get("dit","")),"piroguier")
 await _finish(d)
func test_rebuilt_glows_follow_the_saved_source_without_restarting_an_awakening():
 var d:=await _director();var energy:=d.place.get_node("Energie") as RegionEnergy
 d.host.state.flags["ch8.source"]="liberee";energy.wave=-1;energy._hold=0;energy._lit=false
 energy.refresh_lighting();assert_true(energy._lit);assert_eq(energy.wave,-1.0)
 assert_false(bool(d.host.state.flags.get("region.foret.rallume",false)))
 energy.wave=10;energy._lit=false;energy.refresh_lighting()
 assert_false(energy._lit,"une vague en cours garde ses halos avant son passage")
 assert_eq(energy.wave,10.0)
 d.place.queue_free();await wait_process_frames(4)
