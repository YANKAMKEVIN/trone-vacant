extends RefCounted
const SCENE="ch6_03_soins"
const CARE="mbanda_soin_bras"
const CLOTH="mbanda_linge_tendu"
static func create(owner:Node,start:Vector2=Vector2(9,8.4),extra:Dictionary={})->StoryDirector:
 var state:=Boot.debug_state("chapitre6_region")
 state.flags.merge({"region.lacs":true,"ch6.etape":"soins","recit.ch6_00_raccord":true,"recit.ch6_01_reve":true,"recit.ch6_02_patrouille":true,"deblocage.voie.soin":true},true)
 state.flags.merge(extra,true)
 state.position=Vector3(start.x,0,start.y);state.position.y=RoomLayout.load_place(state.place).ground_y(start.x,start.y)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;owner.add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await owner.wait_process_frames(12)
 owner.assert_null(place.story.runner,"le conducteur ne coupe pas une entrée encore active")
 return place.story
static func find(d:StoryDirector,key:String)->ScenePerformance:
 for node:Node in d.place.get_children():
  if node is ScenePerformance and node.id==key:return node
 return null
