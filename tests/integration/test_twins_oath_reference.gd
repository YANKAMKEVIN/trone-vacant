extends GutTest
## Le serment existe dans les corps : contact, cadrage, lumière puis mêmes conséquences.
var names: Dictionary
var reduced: bool
const ID := "ch14_palais_03_porte"
func before_each() -> void:
	names = HeroNames.flags
	reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false
func after_each() -> void:
	HeroNames.flags = names
	Settings.values.switches["mouvements_reduits"] = reduced

func _place(saved: GameState = null) -> Place:
	var state := saved if saved != null else Boot.debug_state("chapitre14_palais_region")
	if saved == null:
		state.place = "antichambre_trone"
		state.flags["ch14.palais"] = "porte"
		state.flags["ch14.ngono"] = "morte"
		state.flags["ch14.ebongue"] = "mort"
		state.position = Vector3(0,0,-6.4)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = false
	await wait_physics_frames(8)
	place.story.set_physics_process(false)
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	for node in place.get_children():
		if node is ScenePerformance and node.id == key and not node.is_queued_for_deletion():return node
	return null

func _joined(take: ScenePerformance) -> void:
	assert_lt(float(take.actors.sika.pose.last_contact_error.get("Right",INF)),.015,"paumes réellement jointes")
	assert_lt(float(take.hero.pose.last_contact_error.get("Left",INF)),.015,"bras du frère non étiré")
	var points: Dictionary = take.hero.pose.last_points
	assert_lt((points.LeftForeArm as Vector3).y,(points.LeftArm as Vector3).y-.05,"coude relâché sous l’épaule")
	var a := PerformanceReach.palm(take.hero.model.skeleton,"LeftHand")
	var b := PerformanceReach.palm(take.actors.sika.model.skeleton,"RightHand")
	assert_gt((a.basis as Basis).z.dot((b.basis as Basis).z),.98,"axe Z anatomique : doigts côte à côte dans le même sens")
	assert_lt((a.basis as Basis).y.dot((b.basis as Basis).y),-.98,"axe Y anatomique : normales des paumes face à face")

func test_the_real_hands_hold_while_the_first_words_are_read() -> void:
	var place := await _place()
	place.story.play(ID)
	await wait_physics_frames(8)
	var take := _take(place,"porte_mains")
	assert_not_null(take)
	if take == null:return
	for frame in 30:
		await wait_physics_frames(1)
		_joined(take)
	assert_false(place.state.flags.get("deblocage.liee.les_deux_moities",false),"le geste ne donne pas la récompense avant le récit")
	assert_true(place.story.panel.visible)
	var mark := take.get_node("Reperes/serment") as Node3D
	var shot: Dictionary = mark.get_meta("camera_insert")
	var eye: Vector3 = shot.oeil
	assert_gt(eye.z,-7.8,"caméra dans la pièce, pas derrière le mur nord")
	assert_lt(eye.z,7.8)
	for model: Node3D in [take.hero.model,take.actors.sika.model]:
		var skel: Skeleton3D = model.skeleton
		var head := PerformanceReach.point(skel,DialoguePose.bone_of(skel,"Head"))
		assert_almost_eq(DialogueLens.panel_drop(shot,head),0.,.001,"visages au-dessus du panneau")

func test_light_requires_actual_joined_palms_and_cleans_up_with_the_take() -> void:
	var place := await _place()
	ScenePerformance.play(place.story,"porte_lumiere",true)
	await wait_physics_frames(8)
	var take := _take(place,"porte_lumiere")
	assert_not_null(take)
	if take == null:return
	_joined(take)
	var effect = preload("res://game/story/performance_bond.gd")
	effect.update(take,"lien",take.spec.objets.lien,1.8)
	var node: Node3D = take.objects.lien.node
	assert_true(node.visible)
	assert_gt((node.get_node("Lueur") as OmniLight3D).light_energy,0.)
	(take.actors.sika.body as Node3D).position.x -= 2.
	await wait_physics_frames(3)
	effect.update(take,"lien",take.spec.objets.lien,1.8)
	assert_false(node.visible,"aucun effet pour dissimuler des paumes séparées")
	var reference: WeakRef = weakref(node)
	take.free()
	assert_null(reference.get_ref())

func test_old_numeric_checkpoints_still_map_to_the_same_canonical_words() -> void:
	var scene := StoryCatalog.shared().scene(ID)
	var versions: Array = DataFile.load_dict(StoryCheckpoint.LEGACY).scenes[ID]
	var old: Dictionary = versions.filter(func(v: Dictionary) -> bool:return v.source=="143ef044")[0]
	for index in old.ancres.size():
		if not bool(old.valides[index]) or not "" in old.tableaux[index]:continue
		var at := StoryCheckpoint.resolve(scene,{"scene":ID,"index":index,"cinematique":true},{})
		assert_eq("fin" if at==scene.steps.size() else scene.checkpoints[at],str(old.ancres[index]))

func test_reduced_motion_and_reload_restore_the_hold_without_replaying_it() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var place := await _place()
	place.shots_enabled = true
	place.story.play(ID)
	await wait_physics_frames(8)
	var take := _take(place,"porte_mains")
	assert_not_null(take)
	if take == null:return
	assert_null(take.camera)
	_joined(take)
	var words := str(place.story.runner.current().get("texte",""))
	var party := place.state.party.to_dict()
	var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
	place.free()
	Settings.values.switches["mouvements_reduits"] = false
	var loaded := await _place(saved)
	loaded.story.play(ID)
	await wait_physics_frames(8)
	var restored := _take(loaded,"porte_mains")
	assert_not_null(restored)
	if restored == null:return
	assert_null(restored.camera,"une reprise ne rejoue pas le rapprochement")
	_joined(restored)
	assert_eq(str(loaded.story.runner.current().get("texte","")),words)
	assert_true(loaded.state.party.to_dict()==party)

func test_manual_skip_keeps_the_unseen_action_in_the_displayed_line() -> void:
	var place := await _place()
	place.shots_enabled = true
	place.story.play(ID)
	var take := _take(place,"porte_mains")
	assert_not_null(take)
	if take == null:return
	take.settle()
	await wait_physics_frames(8)
	assert_false(place.story.runner.current().has("texte_visible"),"description conservée après passage rapide")
	assert_true(str(place.story.runner.current().get("texte","")).begins_with("(Elle prend"))
	_joined(take)

func test_soft_fingers_close_without_moving_the_joined_palms_then_release() -> void:
	var place := await _place()
	ScenePerformance.play(place.story,"porte_lumiere",true)
	await wait_physics_frames(8)
	var take := _take(place,"porte_lumiere")
	assert_not_null(take)
	if take == null:return
	for held: Dictionary in [take.hero,take.actors.sika]:
		held.pose.breath = 0.
		held.model.set_process(false)
	await wait_physics_frames(4)
	for body: Dictionary in [take.hero,take.actors.sika]:
		var side := "Left" if body == take.hero else "Right"
		var pose := body.pose as PerformancePose
		pose.breath = 0.
		body.model.set_process(false)
		var key := "_prise_"+side
		var curl: Array = pose.angles[key]
		pose.angles[key] = [0,0,0]
		await wait_physics_frames(4)
		assert_true(pose.last_fingers.has(side),"vrai doigt terminal du modèle, pas un point inventé")
		if not pose.last_fingers.has(side):return
		var open_tip: Vector3 = pose.last_fingers[side]
		var wrist: Vector3 = pose.last_points[side+"Hand"]
		pose.angles[key] = curl
		await wait_physics_frames(4)
		assert_lt((pose.last_fingers[side] as Vector3).distance_to(pose.last_points[side+"Hand"]),open_tip.distance_to(wrist)-.002,"doigts légèrement refermés")
		assert_lt((pose.last_points[side+"Hand"] as Vector3).distance_to(wrist),.002,"la flexion ne déplace pas le poignet")
		assert_lt(float(pose.last_contact_error[side]),.015)
		pose.angles[key] = [0,0,0]
		await wait_physics_frames(4)
		assert_lt(((pose.last_fingers[side] as Vector3)-(pose.last_points[side+"Hand"] as Vector3)).distance_to(open_tip-wrist),.003,"retour à la main libre")

func test_the_bond_goes_dark_when_the_exported_palms_are_five_centimetres_apart() -> void:
	var place := await _place()
	ScenePerformance.play(place.story,"porte_lumiere",true)
	await wait_physics_frames(8)
	var take := _take(place,"porte_lumiere")
	assert_not_null(take)
	if take == null:return
	var effect = preload("res://game/story/performance_bond.gd")
	effect.update(take,"lien",take.spec.objets.lien,1.8)
	var light := take.objects.lien.node as Node3D
	assert_true(light.visible)
	var pose: PerformancePose = take.actors.sika.pose
	# Contrat des points réellement exportés par le modifier, sans réévaluer l’IK entre les deux.
	for key: String in ["RightHand","RightHandIndex1"]:
		pose.last_points[key] += Vector3(.05,0,0)
	effect.update(take,"lien",take.spec.objets.lien,1.8)
	assert_false(light.visible,"5 cm d’air ne doivent pas être masqués par la lueur")
	assert_eq((light.get_node("Lueur") as OmniLight3D).light_energy,0.)
