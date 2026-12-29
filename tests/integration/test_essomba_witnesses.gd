extends GutTest
## Les vrais compagnons visibles assistent au geste d’Akissi, sans corps ni équipe imposés.
var names: Dictionary
var reduced: bool

func before_each() -> void:
 names = HeroNames.flags
 reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = names
 Settings.values.switches["mouvements_reduits"] = reduced

func _place() -> Place:
 var state := Boot.debug_state("chapitre14_palais_region")
 state.place = "salle_du_trone"
 state.flags["ch14.palais"] = "duel"
 state.position = Vector3(-1.55,0,.1)
 state.flags.erase(StoryRunner.RESUME_FLAG)
 state.flags.erase(ScenePerformance.TABLEAU_FLAG)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false): state.flags[StoryDirector.runner_flag(str(trigger.recit))] = true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner != null: place.story._end(false)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_04_duel"),state.flags)
 return place

func _take(place: Place, key: String) -> ScenePerformance:
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == key: return node
 return null

func _visible(place: Place) -> Array[Dictionary]:
 var result: Array[Dictionary] = []
 if place.followers != null:
  for f: Dictionary in place.followers.followers:
   if (f.body as Node3D).is_visible_in_tree(): result.append(f.duplicate())
 return result

func test_visible_companions_watch_the_actual_king_and_keep_their_own_bodies() -> void:
 for alternate in [false,true]:
  var place := await _place()
  if alternate and place.followers != null and not place.followers.followers.is_empty():
   PartyEvents.apply(place.state.party,"quitte",{"combattant":place.followers.followers[0].id})
   place.story.host.party_changed()
  var visible := _visible(place)
  assert_gt(visible.size(),0)
  var party := place.state.party.to_dict()
  var positions := {}
  for f: Dictionary in visible: positions[f.id] = (f.body as Node3D).global_position
  ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
  ScenePerformance.play(place.story,"essomba_yeux_fermes")
  var take := _take(place,"essomba_yeux_fermes")
  take.set_process(false)
  for i in 30:
   take._apply(1.7)
   await wait_process_frames(1)
  var king := StagingCast.find(place,place.story.cast,"essomba")
  var target := PerformanceReach.point(king.skeleton,DialoguePose.bone_of(king.skeleton,"Head"))
  for f: Dictionary in visible:
   var pose := (f.model as CharacterModel).skeleton.get_node_or_null("JeuCorps") as PerformancePose
   assert_not_null(pose)
   if pose != null: assert_lt(pose.last_gaze_error,.6,"la tête regarde aussi le roi")
   var face := FaceLife.of(f.model)
   assert_not_null(face)
   if face != null:
    assert_true(face.target.is_finite(),str(f.id)+": les yeux visent le mourant")
    if face.target.is_finite(): assert_lt(face.target.distance_to(target),.3)
    assert_false(face._mood.is_empty(),str(f.id)+": réaction retenue reconnue")
   assert_lt((f.body as Node3D).global_position.distance_to(positions[f.id]),.01,"appuis conservés, pas de téléportation")
   assert_true((f.body as Node3D).is_visible_in_tree())
  assert_eq(_visible(place).size(),visible.size(),"aucun troisième corps forcé")
  assert_eq(place.state.party.to_dict(),party)
  take.settle()
  place.story._end(false)
  await wait_process_frames(3)
  for f: Dictionary in visible:
   assert_false(f.model.has_meta("garde_pose"),"pose libérée au retour")
  place.free()

func test_reduced_motion_and_reload_keep_the_attention_without_an_extra_body() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
 await ScenePerformance.play(place.story,"essomba_yeux_fermes")
 await wait_process_frames(12)
 var ids: Array[String] = []
 for f: Dictionary in _visible(place):
  ids.append(str(f.id))
  assert_true(FaceLife.of(f.model).target.is_finite(),"regard maintenu après la prise instantanée")
 var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
 place.free()
 HeroNames.flags = saved.flags
 place = Place.create(saved)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner != null: place.story._end(false)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_04_duel"),saved.flags)
 ScenePerformance.restore(place.story,place.story.runner.scene.id)
 await wait_process_frames(12)
 var restored := _take(place,"essomba_yeux_fermes")
 assert_not_null(restored)
 if restored != null:
  assert_false(restored.playing)
  assert_null(restored.camera)
 for f: Dictionary in _visible(place):
  assert_has(ids,str(f.id),"seuls les compagnons réellement présents reviennent")
  assert_true(FaceLife.of(f.model).target.is_finite())
 place.story._end(false)
 await wait_process_frames(3)
 place.free()

func test_a_lone_hero_does_not_invent_companions() -> void:
 var place := await _place()
 for f: Dictionary in _visible(place):
  PartyEvents.apply(place.state.party,"quitte",{"combattant":f.id})
 place.story.host.party_changed()
 # Retirer aussi les remplaçants qui viennent de passer parmi les deux visibles.
 for id: String in place.state.party.active.duplicate():
  if id != place.state.party.chief: PartyEvents.apply(place.state.party,"quitte",{"combattant":id})
 place.story.host.party_changed()
 assert_eq(_visible(place).size(),0)
 var party := place.state.party.to_dict()
 ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
 await ScenePerformance.play(place.story,"essomba_yeux_fermes",true)
 assert_eq(_visible(place).size(),0)
 assert_eq(place.state.party.to_dict(),party)
 place.story._end(false)
 await wait_process_frames(3)
 place.free()


func test_attention_begins_at_the_last_breath_and_akissi_does_not_snap_at_the_next_gesture() -> void:
 for mode in ["joue","reduit","repris"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduit"
  var place:=await _place()
  var visible:=_visible(place)
  var party:=place.state.party.to_dict()
  place.story.cast.refresh()
  var akissi:=StagingCast.find(place,place.story.cast,"akissi")
  assert_false(akissi.is_empty(),"la distribution du duel est réellement active")
  if akissi.is_empty():place.free();return
  var at: Vector3=akissi.body.global_position
  ScenePerformance.play(place.story,"essomba_dernier_souffle",mode=="repris")
  var take:=_take(place,"essomba_dernier_souffle")
  if mode=="joue":
   for tick in 240:
    await wait_physics_frames(1)
    if take.time>=1.6 or not take.playing:break
  take.set_process(false)
  await wait_physics_frames(20)
  assert_true(take.actors.has("akissi"),"Akissi réagit dès les derniers mots, pas seulement au geste suivant")
  var king:=StagingCast.find(place,place.story.cast,"essomba")
  var target:=StagingCast.face_of(king,1.48)
  for who: String in ["akissi"]:
   var body:=StagingCast.find(place,place.story.cast,who)
   var face:=FaceLife.of(body.frame)
   assert_true(face.target.is_finite(),mode+": les yeux visent le roi")
   if face.target.is_finite():assert_lt(face.target.distance_to(target),.12)
   assert_false(face._mood.is_empty(),"une réaction retenue, sans sourire de repos")
   var pose:=body.skeleton.get_node_or_null("JeuCorps") as PerformancePose
   assert_not_null(pose)
   if pose!=null:assert_lt(pose.last_gaze_error,10.,"le visage s’incline vers le mourant")
  assert_lt(akissi.body.global_position.distance_to(at),.01,"position de scène conservée")
  for follower: Dictionary in visible:
   var face:=FaceLife.of(follower.model)
   assert_true(face.target.is_finite(),str(follower.id)+": témoin attentif dès la chute")
  assert_eq(place.state.party.to_dict(),party)
  take.settle()
  await wait_physics_frames(2)
  var before: Transform3D=akissi.body.global_transform
  var live_face:=FaceLife.of(akissi.frame)
  var head_before: Basis=live_face._posed_space.basis
  ScenePerformance.play(place.story,"essomba_yeux_fermes")
  var next:=_take(place,"essomba_yeux_fermes")
  next.set_process(false)
  if mode!="reduit":
   await wait_physics_frames(4)
   assert_lt(Quaternion(live_face._posed_space.basis.orthonormalized()).angle_to(Quaternion(head_before.orthonormalized())),.08,"le raccord conserve aussi l’inclinaison réelle du visage")
   assert_lt(akissi.body.global_position.distance_to(before.origin),.01,"aucun saut à l’approche du visage")
   assert_lt(Quaternion(akissi.body.global_basis).angle_to(Quaternion(before.basis)),.03,"aucune rotation sèche au raccord")
  else:
   assert_null(next.camera,"le mode réduit rejoint directement le tableau sans mouvement de caméra")
  next.settle()
  place.story._end(false)
  place.free()
  await wait_physics_frames(2)
