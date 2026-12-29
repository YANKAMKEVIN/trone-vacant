extends GutTest
## Régression sur les vrais corps : des données de contact ne prouvent pas leur application.
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place() -> Place:
 var state := Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"] = "vallee"
 state.position = Vector3(112.5,0,50.5)
 state.position.y = RoomLayout.load_place(state.place).ground_y(112.5,50.5)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch10_03_tamo"),state.flags)
 return place

func test_the_playable_hero_receives_both_healing_contacts() -> void:
 var place := await _place()
 var party := place.state.party.to_dict()
 ScenePerformance.play(place.story,"tamo_soin")
 var take := place.get_node("Interpretation") as ScenePerformance
 take.set_process(false)
 var pose: PerformancePose = take.hero.pose
 assert_eq(pose.contacts.size(),2,"les deux mains sont liées au vrai corps de Sika")
 for at: float in [2.2,3.4,4.4]:
  take._apply(at)
  await wait_process_frames(8)
  for side: String in ["Left","Right"]:
   assert_true(pose.contacts.has(side),side)
   assert_lt(float(pose.last_contact_error.get(side,INF)),.04,side+": contact rendu")
   if not pose.contacts.has(side): continue
   var palm := PerformanceReach.palm(place.player.model.skeleton,side+"Hand")
   var target := pose._target(pose.contacts[side])
   assert_lt((palm.center as Vector3).distance_to(target),.04,"la peau, pas le poignet")
   assert_gt((palm.basis as Basis).y.dot((pose.contacts[side].normale as Vector3).normalized()),.97,"la paume regarde les côtes")
  for point: Vector3 in pose.last_ground_points:
   assert_gte(point.y,place.player.global_position.y-.01,"les pieds ne traversent pas le sol")
  assert_lt((pose.last_points.LeftLeg as Vector3).y-place.player.global_position.y,.15,"un genou près du sol")
 assert_eq(place.state.party.to_dict(),party,"le soin narratif ne distribue pas de récompense")
 place.free()

func test_recovery_releases_the_hands_before_standing_and_returns_control() -> void:
 var place := await _place()
 place.player.set_physics_process(true)
 ScenePerformance.play(place.story,"tamo_soin")
 var care := place.get_node("Interpretation") as ScenePerformance
 care.settle()
 await wait_process_frames(5)
 var low: Vector3 = care.hero.pose.last_points.Head
 ScenePerformance.play(place.story,"tamo_relever")
 var recovery: ScenePerformance
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == "tamo_relever": recovery = node
 assert_not_null(recovery)
 assert_true(care.objects.is_empty(),"aucune lueur ne reste suspendue après le retrait")
 recovery.set_process(false)
 recovery._apply(1.3)
 await wait_process_frames(5)
 assert_eq(float(recovery.hero.pose.contact_weight),0.0,"retrait avant le relevé")
 recovery._apply(3.1)
 await wait_process_frames(5)
 var high: Vector3 = recovery.hero.pose.last_points.Head
 assert_gt(high.y-low.y,.3,"un vrai redressement")
 recovery.settle()
 await wait_process_frames(3)
 assert_true(recovery.hero.is_empty())
 assert_true(recovery.actors.has("tamo"),"il garde sa pose sobre pendant la réponse")
 assert_true(place.player.is_physics_processing())
 assert_false(place.player.model.has_meta("garde_pose"))
 assert_false(place.state.flags.get("tamo.compagnon",false))
 var model: CharacterModel = recovery.actors.tamo.model
 place.story.scene_finished.emit("ch10_03_tamo")
 await wait_process_frames(4)
 assert_false(model.has_meta("garde_pose"),"le dialogue rend aussi le corps de Tamo")
 place.free()

func test_a_saved_care_restores_the_touch_without_recruiting_or_spending() -> void:
 var place := await _place()
 ScenePerformance.play(place.story,"tamo_soin")
 (place.get_node("Interpretation") as ScenePerformance).settle()
 var state := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
 var party := state.party.to_dict()
 place.free()
 var restored := await _place()
 restored.state.flags[ScenePerformance.TABLEAU_FLAG] = state.flags[ScenePerformance.TABLEAU_FLAG]
 ScenePerformance.restore(restored.story,"ch10_03_tamo")
 await wait_process_frames(7)
 var pose := restored.player.model.skeleton.get_node("JeuCorps") as PerformancePose
 assert_not_null(pose)
 assert_eq(pose.contacts.size(),2)
 assert_lt(float(pose.last_contact_error.get("Right",INF)),.04)
 assert_eq(restored.state.party.to_dict(),party)
 assert_false(restored.state.flags.get("tamo.compagnon",false))
 var witness := StagingCast.find(restored,restored.story.cast,"ndeye")
 var witness_face := FaceLife.of(witness.frame)
 assert_not_null(witness_face)
 if witness_face != null: assert_true(witness_face.target.is_finite(),"la reprise restaure aussi les yeux du témoin")
 restored.free()

func test_reduced_motion_and_skip_finish_in_the_same_released_state() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 ScenePerformance.play(place.story,"tamo_soin")
 await wait_process_frames(6)
 var care := place.get_node("Interpretation") as ScenePerformance
 assert_false(care.playing)
 assert_null(care.camera)
 assert_lt(float(care.hero.pose.last_contact_error.get("Left",INF)),.04)
 ScenePerformance.play(place.story,"tamo_relever")
 await wait_process_frames(4)
 assert_false(place.player.model.has_meta("garde_pose"))
 assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise),"tamo_relever")
 place.free()

func test_recruitment_hands_the_visible_body_to_exploration_even_in_reserve() -> void:
 for reduced in [false,true]:
  Settings.values.switches["mouvements_reduits"] = reduced
  var place := await _place()
  _settle_recovery(place)
  place.story.host.set_exploring(false)
  if place.camera_rig._tween != null and place.camera_rig._tween.is_valid(): place.camera_rig._tween.custom_step(1.0)
  var source := place.story.cast.member("tamo")
  var at := source.global_position
  place.followers.set_physics_process(false)
  PartyEvents.apply(place.state.party,"rejoint",{"combattant":"tamo","actif":not reduced})
  place.story.host.party_changed()
  assert_true("tamo" in (place.state.party.reserve if reduced else place.state.party.active),"le choix actif / réserve du récit est conservé")
  place.state.flags["tamo.compagnon"] = true
  place.state.flags["ch10.etape"] = "vallee_soir"
  var party := place.state.party.to_dict()
  var flags := place.state.flags.duplicate(true)
  place.story._end(false)
  assert_almost_eq(place.camera_rig.arm.spring_length,float(place.camera_rig.settings.distance),.001,"la coupe rend aussi le vrai bras d’exploration")
  await wait_process_frames(2)
  var bodies := place.followers.followers.filter(func(f: Dictionary) -> bool: return f.id == "tamo")
  assert_eq(bodies.size(),1,"Tamo ne disparaît pas derrière la notification")
  if bodies.size() == 1:
   assert_true((bodies[0].body as Node3D).is_visible_in_tree())
   assert_lt((bodies[0].body as Node3D).global_position.distance_to(at),.15,"continuité depuis ses appuis réels")
  assert_false(source.visible,"aucun double du personnage")
  assert_null(place.story.staging.camera,"retour par une coupe sans panoramique vide")
  assert_lte(place.followers.followers.size(),place.followers.trail.max_followers)
  assert_eq(place.state.party.to_dict(),party,"ni actif, ni objet, ni récompense changés")
  flags.erase(ScenePerformance.TABLEAU_FLAG)
  assert_eq(place.state.flags,flags,"aucun nouveau drapeau persistant")
  place.free()

func _settle_recovery(place: Place) -> bool:
 ScenePerformance.play(place.story,"tamo_relever")
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id == "tamo_relever": child.settle()
 return true

func test_witnesses_look_at_the_patient_instead_of_staring_past_the_care() -> void:
 for absent in [false,true]:
  var place := await _place()
  if absent:
   PartyEvents.apply(place.state.party,"quitte",{"combattant":"ndeye"})
   place.story.host.party_changed()
  ScenePerformance.play(place.story,"tamo_soin")
  var take := place.get_node("Interpretation") as ScenePerformance
  take.set_process(false)
  for frame in 30:
   take._apply(3.4)
   await wait_process_frames(1)
  var patient: PerformancePose = take.actors.tamo.pose
  var watched := 0
  for who: String in take.actors:
   if who == "tamo": continue
   watched += 1
   var pose: PerformancePose = take.actors[who].pose
   assert_true(pose.focus_point.is_finite(),who+": cible réelle du regard")
   assert_lt(pose.focus_point.distance_to(patient.last_points.Head),.3,who+": regard vers le patient")
   assert_lt(pose.last_gaze_error,.5,who+": tête effectivement orientée")
   var face := FaceLife.of(take.actors[who].model)
   assert_not_null(face)
   if face != null:
    assert_true(face.target.is_finite(),who+": les yeux suivent aussi")
  assert_eq(watched,2,"deux témoins visibles, aucun troisième corps forcé")
  var face := FaceLife.of(take.actors.tamo.model)
  assert_false(face._mood.is_empty(),"la douleur ne se perd pas sur une humeur inconnue")
  take.settle()
  place.free()

func test_reduced_care_keeps_the_witness_eyes_bound_after_the_take_settles() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 await ScenePerformance.play(place.story,"tamo_soin")
 var take := place.get_node("Interpretation") as ScenePerformance
 assert_false(take.playing)
 await wait_process_frames(12)
 for who: String in take.actors:
  if who == "tamo": continue
  var pose: PerformancePose = take.actors[who].pose
  var face := FaceLife.of(take.actors[who].model)
  assert_true(pose.focus_point.is_finite(),who+": le tableau tient le regard")
  assert_true(face.target.is_finite(),who+": les yeux restent liés sans piste en lecture")
 place.free()

func test_the_approach_stops_before_sika_lowers_her_knees_and_hands() -> void:
 var place := await _place()
 ScenePerformance.play(place.story,"tamo_soin")
 var take := place.get_node("Interpretation") as ScenePerformance
 take.set_process(false)
 var support: Vector3
 var first_head: Vector3
 for at: float in [.75,1.1,1.5]:
  take._apply(at)
  await wait_process_frames(6)
  var head: Vector3 = take.hero.pose.last_points.Head
  if at == .75:
   support = place.player.global_position
   first_head = head
  else:
   assert_lt(place.player.global_position.distance_to(support),.005,"appui arrêté pendant l’agenouillement")
  assert_almost_eq(float(take.hero.pose.contact_weight),0.,.001,"mains libres pendant la descente")
 assert_gt(first_head.y-(take.hero.pose.last_points.Head as Vector3).y,.2,"la descente se fait sur place")
 var gap := (take.hero.pose.last_face as Vector3).distance_to(take.actors.tamo.pose.last_face)
 assert_gt(gap,.28,"les fronts restent séparés au soin")
 take.settle()
 place.free()
 await wait_process_frames(2)

func test_recovery_keeps_the_two_head_silhouettes_separate_after_withdrawal() -> void:
 var place:=await _place()
 ScenePerformance.play(place.story,"tamo_soin",true)
 await wait_physics_frames(4)
 ScenePerformance.play(place.story,"tamo_relever")
 var recovery:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="tamo_relever":recovery=node
 var minimum:=INF
 var samples:=0
 for frame in 360:
  await wait_physics_frames(1)
  if recovery.hero.is_empty():break
  if recovery.time>=1.0 and recovery.time<=3.0:
   samples+=1
   minimum=minf(minimum,(recovery.hero.pose.last_face as Vector3).distance_to(recovery.actors.tamo.pose.last_face))
  if not recovery.playing:break
 assert_gt(samples,15,"relevé lu sans saut direct au tableau")
 assert_gt(minimum,.35,"les deux inclinaisons ne referment pas les têtes l'une contre l'autre")
 recovery.settle()
 place.free()
 await wait_process_frames(2)

func test_continuous_care_keeps_both_hands_reachable_through_the_hold() -> void:
 var place := await _place()
 ScenePerformance.play(place.story,"tamo_soin")
 var take := place.get_node("Interpretation") as ScenePerformance
 var maximum := {"Left":0.0,"Right":0.0}
 var samples := 0
 for frame in 360:
  await wait_physics_frames(1)
  if not take.playing or take.time >= 4.25: break
  if take.time < 2.2: continue
  samples += 1
  for side: String in maximum:
   maximum[side] = maxf(maximum[side],float(take.hero.pose.last_contact_error.get(side,INF)))
 assert_gt(samples,15,"lecture réelle, sans sauter directement au tableau de soin")
 assert_gte(take.time,4.2,"le conducteur atteint le maintien sans attente non bornée")
 for side: String in maximum:
  assert_lt(float(maximum[side]),.04,side+": contact tenu pendant la lecture continue")
 take.settle()
 for frame in 90:
  await wait_physics_frames(1)
  for side: String in maximum:
   maximum[side] = maxf(maximum[side],float(take.hero.pose.last_contact_error.get(side,INF)))
 for side: String in maximum:
  assert_lt(float(maximum[side]),.04,side+": le tableau tenu ne reprend pas un repos qui écarte les mains")
 place.free()
 await wait_process_frames(2)
