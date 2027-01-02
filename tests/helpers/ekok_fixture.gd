extends RefCounted
const SCENE="ch8_03_soir"
const CARE="ekok_soin_enfant"
const CAPTION="(L'enfant est sec comme une feuille. Elle pose les mains sur son front, et la Source répond, doucement.)"
static func create(owner:Node,start:=Vector2(-4,9))->StoryDirector:
 var state:=Boot.debug_state("chapitre8_region")
 state.flags.merge({"region.foret":true,"ch8.etape":"soir","ch8.pas":3,"recit.ch8_02_refus":true,"deblocage.voie.soin":true},true)
 state.position=Vector3(start.x,0,start.y);state.position.y=RoomLayout.load_place(state.place).ground_y(start.x,start.y)
 state.moment="soir";ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;owner.add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await owner.wait_process_frames(12);owner.assert_null(place.story.runner)
 return place.story
static func start(d:StoryDirector):d.play(SCENE);d._next()
static func take(d:StoryDirector)->ScenePerformance:
 for node:Node in d.place.get_children():
  if node is ScenePerformance and node.id==CARE:return node
 return null
static func finish(owner:Node,d:StoryDirector):
 for i in 30:
  if d.runner==null:break
  if d._waiting_event:await owner.wait_process_frames(2)
  else:d._next()
 owner.assert_null(d.runner)
 owner.assert_eq(str(d.host.state.flags.get("ch8.etape","")),"couvert")
 owner.assert_eq(int(d.host.state.flags.get("ch8.pas",0)),4)
 owner.assert_true(bool(d.host.state.flags.get("province.foret_racines",false)))
 d.place.queue_free();await owner.wait_process_frames(4)
