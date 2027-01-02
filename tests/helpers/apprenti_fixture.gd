extends RefCounted
const SCENE="ch7_07_forge"
const CARE="sombe_soin_apprenti"
static func create(owner:Node,herb:=true)->StoryDirector:
 var state:=Boot.debug_state("chapitre7_region")
 state.flags.merge({"region.collines":true,"ch7.etape":"forge","recit.ch7_02_sombe":true,"objet.herbe_cendre":herb},true)
 state.position=Vector3(0,6,-6);state.moment="soir";ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;owner.add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await owner.wait_process_frames(12);owner.assert_null(place.story.runner)
 return place.story
static func take(d:StoryDirector)->ScenePerformance:
 for node:Node in d.place.get_children():
  if node is ScenePerformance and node.id==CARE:return node
 return null
