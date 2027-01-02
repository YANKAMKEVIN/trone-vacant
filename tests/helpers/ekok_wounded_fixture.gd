extends RefCounted
const SCENE="ch8_05_blesses"
const CARE="ekok_soin_blesse"
const CAPTION="(Des coupures de lance, une jambe brûlée. Elle soigne jusqu'à ce que ses mains tremblent.)"
static func create(owner:Node,start:=Vector2(111.7,-23.3))->StoryDirector:
 var state:=Boot.debug_state("chapitre8_region")
 state.flags.merge({"region.foret":true,"ch8.etape":"camp","ch8.pas":5,"deblocage.voie.soin":true},true)
 state.moment="jour";state.position=Vector3(start.x,0,start.y)
 state.position.y=RoomLayout.load_place(state.place).ground_y(start.x,start.y)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;owner.add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await owner.wait_process_frames(12);owner.assert_null(place.story.runner)
 return place.story
static func take(d:StoryDirector)->ScenePerformance:
 for n:Node in d.place.get_children():
  if n is ScenePerformance and n.id==CARE:return n
 return null
static func begin(d:StoryDirector):d.play(SCENE);d._next()
static func settle(d:StoryDirector):
 var performance:=take(d)
 if performance!=null and performance.playing:performance.settle()
static func rumour_checkpoint(d:StoryDirector)->Dictionary:
 var scene:=StoryCatalog.shared().scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("dit","")=="piroguier":
   var checkpoint:=StoryCheckpoint.capture(scene,i,true)
   checkpoint.index=3 # Indice de l'ancien récit ; l'ancre doit retrouver la vraie ligne.
   return checkpoint
 return {}
static func finish(owner:Node,d:StoryDirector):
 for i in 40:
  if d.runner==null:break
  settle(d)
  if d._waiting_event:await owner.wait_physics_frames(10)
  else:d._next()
 owner.assert_null(d.runner)
 owner.assert_false(d.host.state.flags.has(ScenePerformance.TABLEAU_FLAG),"tableau de scène effacé à la fin")
 owner.assert_eq(str(d.host.state.flags.get("ch8.etape","")),"fromager")
 owner.assert_eq(int(d.host.state.flags.get("ch8.pas",0)),6)
 d.place.queue_free();await owner.wait_process_frames(4)
