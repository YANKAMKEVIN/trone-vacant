extends GutTest
## Les pertes du siège restent dans le vrai lieu ; aucune nouvelle conséquence ni sauvegarde narrative.
var names: Dictionary
func before_each():names=HeroNames.flags
func after_each():HeroNames.flags=names
func _place(dear: String="abena", saved: GameState=null) -> Place:
 var state:=saved if saved!=null else Boot.debug_state("chapitre14_region")
 state.place="capitale_region"
 state.position=Vector3(2,0,-68)
 state.flags.merge({"ch14.etape":"palais","ch14.palais":"palais","ch14.siege":"fini","fin.issue":"prix_fort","fin.etre_cher":dear,"ch14.etonde":"tombee","recit.ch14_04_porte":true,"recit.ch14_05_jonction":true},true)
 ArmyEvents.apply(state,"tombe",{})
 ChapterCards.mark_seen(state.flags)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=false
 await wait_physics_frames(12)
 place.story.set_physics_process(false)
 return place
func _takes(place: Place, key: String) -> Array:
 return place.get_children().filter(func(node: Node):return node is ScenePerformance and node.id==key and not node.is_queued_for_deletion())
func _check(place: Place, key: String, who: String, height: float) -> void:
 var takes:=_takes(place,key)
 assert_eq(takes.size(),1,"un seul corps posé")
 if takes.size()!=1:return
 var take: ScenePerformance=takes[0]
 assert_true(take.actors.has(who))
 if not take.actors.has(who):return
 var actor: Dictionary=take.actors[who]
 var head: Vector3=actor.pose.last_points.Head
 assert_gte(head.y-height,.11,"crâne hors du terrain")
 assert_lt(head.y-height,.35,"le mort reste couché")
 assert_almost_eq(FaceLife.of(actor.model).closed_lids,1.,.001)
 var collider: CollisionShape3D=actor.body.get_node("Collision")
 assert_true(collider.shape is BoxShape3D)
 if collider.shape is BoxShape3D:assert_lt(collider.shape.size.y,.6,"pas de capsule debout invisible")
 assert_false(place.state.flags.has(ScenePerformance.TABLEAU_FLAG))
 assert_false(place.state.flags.has(StoryRunner.RESUME_FLAG))
func test_all_thirteen_losses_and_etonde_keep_their_fallen_bodies() -> void:
 for dear in ["ela","boue","ndeye","nafi","coumba","abena","yande","ekwalla","tamo","awa","koffi","yao","tidiane_guerrier"]:
  var place:=await _place(dear)
  _check(place,"jonction_corps","tidiane" if dear=="tidiane_guerrier" else dear,15.)
  _check(place,"porte_corps","etonde",place.layout.ground_y(95.4,-9.6))
  place.queue_free()
  await wait_physics_frames(6)
func test_save_reload_and_refresh_keep_one_body_without_changing_the_party() -> void:
 var place:=await _place()
 var party:=place.state.party.to_dict()
 var restored:=GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
 place.queue_free()
 await wait_physics_frames(6)
 var loaded:=await _place("abena",restored)
 for i in 3:loaded.story.cast.refresh()
 await wait_physics_frames(6)
 _check(loaded,"jonction_corps","abena",15.)
 assert_eq(loaded.state.party.to_dict(),party)
func test_wounded_branches_and_2d_do_not_get_these_corpses() -> void:
 var actors:=StoryCatalog.actors("capitale_region")
 for flags: Dictionary in [{"recit.ch14_05_jonction":true,"fin.issue":"couronnement","fin.etre_cher_blesse":"nafi"},{"recit.ch14_05_jonction":true,"fin.issue":"exil","fin.etre_cher_blesse":"boue"},{}]:
  for entry: Dictionary in actors:
   var condition:=str(entry.get("si_3d_apres",""))
   if not condition.is_empty():assert_false(StoryScene.holds(condition,flags))
 for actor: Dictionary in actors:
  if not str(actor.id).begins_with("cher_") and actor.id!="etonde_porte":continue
  assert_true(actor.has("pendant"),"la 2D reste limitée à la scène")
  assert_false(actor.has("si_apres"),"extension exclusivement 3D")
