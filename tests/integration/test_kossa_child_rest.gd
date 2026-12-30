extends GutTest
const Handoff=preload("res://game/story/performance_actor_handoff.gd")
var names:Dictionary
func before_each():names=HeroNames.flags
func after_each():HeroNames.flags=names
func _place(healed:bool=false,phase:String="fievre_kossa",saved:GameState=null) -> Place:
 var state:=saved if saved!=null else Boot.debug_state("chapitre4_region")
 state.flags.merge({"ch4.etape":phase,"recit.ch4_03_kossa":true,"kossa.malade_1":healed},true)
 state.position=Vector3(84.6,0,71.8);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=false;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false);await wait_process_frames(6)
 return place
func _tables(place:Place) -> Array:
 return place.get_children().filter(func(node:Node)->bool:return node is ScenePerformance and node.id in ["kossa_enfant_fievre","kossa_enfant_repos"] and not node.is_queued_for_deletion())
func _check(place:Place,healed:bool):
 var tables:=_tables(place);assert_eq(tables.size(),1)
 if tables.size()!=1:return
 var take:ScenePerformance=tables[0]
 assert_eq(take.id,"kossa_enfant_repos" if healed else "kossa_enfant_fievre")
 assert_true(take.actors.has("fils_kossa"));assert_true(take.objects.has("natte_fils_kossa"))
 if not take.actors.has("fils_kossa"):return
 var actor:Dictionary=take.actors.fils_kossa
 var head:Vector3=actor.pose.last_points.Head;var root:Node3D=actor.body
 assert_lt(head.y-root.position.y,.3,"un enfant couché, pas un modèle debout")
 assert_gt(head.z-root.position.z,.3)
 var collider:CollisionShape3D=root.get_node("Collision")
 assert_true(collider.shape is BoxShape3D)
 if collider.shape is BoxShape3D:assert_lt(collider.shape.size.y,.6)
 var face:=FaceLife.of(actor.model)
 assert_almost_eq(face.closed_lids,0. if healed else .8,.001)
 var mat:Node3D=take.objects.natte_fils_kossa.node
 assert_almost_eq(float(mat.get_meta("echelle")),.65,.001)
 assert_false(place.story.is_playing());assert_false(place.state.flags.has(ScenePerformance.TABLEAU_FLAG))
func test_feverish_and_recovering_children_rest_without_quest_effects():
 for healed:bool in [false,true]:
  var place:=await _place(healed);var flags:=place.state.flags.duplicate(true);var party:=place.state.party.to_dict()
  _check(place,healed)
  for i in 3:place.story.cast.refresh()
  await wait_process_frames(6);_check(place,healed)
  assert_eq(place.state.flags,flags);assert_true(place.state.party.to_dict()==party)
  place.free();await wait_process_frames(4)
func test_save_reload_restores_the_same_child_and_mat_without_replaying_dialogue():
 var place:=await _place(true);var party:=place.state.party.to_dict()
 var envelope:=SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8));assert_true(envelope.ok)
 var state:=GameState.from_dict(envelope.payload);place.free();await wait_process_frames(4)
 var loaded:=await _place(true,"fievre_kossa",state);_check(loaded,true);assert_true(loaded.state.party.to_dict()==party)
func test_story_can_take_the_patient_and_mat_then_return_them_to_rest():
 var place:=await _place();var old:ScenePerformance=_tables(place)[0]
 var spec:=old.spec.duplicate(true);spec.persistant=false;spec.cede_au_recit=false
 place.story.play("ch4_03_malade_1")
 Handoff.release_previous(place,spec)
 var take:=ScenePerformance.new();take.place=place;take.spec=spec;take.id="essai_soin_enfant";take.instant=true;place.add_child(take);take.run()
 var mat:Node3D=take.objects.natte_fils_kossa.node;var identity:=mat.get_instance_id()
 await wait_process_frames(4)
 assert_false(is_instance_valid(old));assert_true(is_instance_valid(mat));assert_eq(mat.get_instance_id(),identity)
 place.story._end(false);await wait_process_frames(12)
 _check(place,false)
 assert_false(is_instance_valid(take))
 var model:CharacterModel=StagingCast.find(place,place.story.cast,"fils_kossa").model
 assert_eq(model.skeleton.find_children("JeuCorps","PerformancePose",true,false).size(),1,"une seule pose après libération différée")
func test_departure_hides_the_patient_and_disables_his_collision():
 var place:=await _place();place.state.flags["ch4.etape"]="rempart";place.story.cast.refresh();await wait_process_frames(4)
 assert_false(place.story.cast.shows("fils_kossa"))
 var body:=place.story.cast.member("fils_kossa");assert_false(body.visible)
 assert_true((body.get_node("Collision") as CollisionShape3D).disabled)
func test_the_additional_patient_is_3d_only_and_does_not_replace_the_existing_brother():
 var place:=await _place()
 assert_true(place.story.cast.shows("villageois"));assert_true(place.story.cast.shows("fils_kossa"))
 assert_false(StoryCatalog.actors("source_region").any(func(actor:Dictionary)->bool:return actor.get("personnage")=="fils_kossa"))
