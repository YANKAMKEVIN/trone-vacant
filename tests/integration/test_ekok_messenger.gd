extends GutTest
## Le récit du fleuve a son propre interlocuteur, y compris à la reprise.
const SCENE="ch8_05_blesses"
var previous_flags:Dictionary
func before_each():previous_flags=HeroNames.flags
func after_each():HeroNames.flags=previous_flags
func _director()->StoryDirector:
 var state:=Boot.debug_state("chapitre8_region")
 state.flags.merge({"region.foret":true,"ch8.etape":"camp","ch8.pas":5},true)
 state.position=Vector3(112.6,0,-22.6)
 state.position.y=RoomLayout.load_place(state.place).ground_y(state.position.x,state.position.z)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 assert_null(place.story.runner)
 return place.story
func _speaker(d:StoryDirector):
 var speaker:=StagingCast.find(d.place,d.cast,"piroguier")
 assert_false(speaker.is_empty(),"un corps réel porte la rumeur")
 if speaker.is_empty():return
 assert_eq(str(speaker.model.id),"batelier")
 assert_eq(str(d.staging.shot.get("qui","")),"piroguier","la caméra ne se rabat pas sur Sika")
 assert_false(d.staging.camera.is_position_behind(StagingCast.face_of(speaker,1.48)))
 assert_eq(d.cast.members.filter(func(m:Dictionary)->bool:return str(m.who)=="piroguier" and m.body.visible).size(),1)
func _finish(d:StoryDirector):
 for i in 12:
  if d.runner==null:break
  d._next();await wait_process_frames(2)
 assert_null(d.runner)
 assert_eq(str(d.host.state.flags.get("ch8.etape","")),"fromager")
 assert_eq(int(d.host.state.flags.get("ch8.pas",0)),6)
 assert_true(StagingCast.find(d.place,d.cast,"piroguier").is_empty(),"le messager repart après cet échange")
 d.place.queue_free();await wait_process_frames(4)
func test_actual_messenger_is_framed_after_the_night_card_and_leaves_without_recruitment():
 var d:=await _director();var party:=d.host.state.party.to_dict().duplicate(true)
 assert_true(StagingCast.find(d.place,d.cast,"piroguier").is_empty())
 d.play(SCENE);d._next()
 preload("res://tests/helpers/ekok_wounded_fixture.gd").settle(d)
 for i in 240:
  if not d._waiting_event and d.runner!=null and d.runner.current().get("dit","")=="piroguier":break
  await wait_physics_frames(1)
 await wait_process_frames(3)
 assert_eq(str(d.runner.current().get("dit","")),"piroguier","le carton est réellement terminé")
 _speaker(d)
 assert_eq(d.host.state.party.to_dict(),party)
 await _finish(d)
func test_old_resume_on_the_first_rumour_keeps_one_actual_messenger_and_the_same_outcome():
 var d:=await _director();var party:=d.host.state.party.to_dict().duplicate(true)
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":SCENE,"index":3,"cinematique":true}
 d.play(SCENE);await wait_process_frames(4)
 assert_eq(str(d.runner.current().get("dit","")),"piroguier")
 _speaker(d);assert_eq(d.host.state.party.to_dict(),party)
 await _finish(d)
