extends GutTest
## Après le duel de l'autel : Owona recule blessé, la main au flanc, et Mère Aya vient de la
## porte par la cour avant de parler. Les gestes n'offrent ni bonus ni combat.
const BRANCHES := {
	"montree": {"avant": "autel_sika_se_montre", "retrait": "autel_retrait_montree", "combat": "owona_montree", "main": "Left"},
	"cachee": {"avant": "autel_owona_contourne", "retrait": "autel_retrait_cachee", "combat": "owona", "main": "Left"}}
const GATE := Vector2(-41.6, -20)
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
	previous_flags = HeroNames.flags
	previous_reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
	HeroNames.flags = previous_flags
	Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(room: String = "source_region", saved: GameState = null) -> Place:
	var state := saved if saved != null else Boot.debug_state("chapitre3_region")
	state.place = room
	state.flags["ch3.etape"] = "fouille"
	state.flags["ch3.cour_traversee"] = true
	state.flags["deblocage.voie.vision"] = true
	if saved == null:
		state.position = Vector3(-42.4, 0, -47) if room == "source_region" else Vector3(-9, 0, -9)
		state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	await wait_process_frames(6)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_06_autel"), state.flags)
	place.story.cast.refresh()
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	ScenePerformance.play(place.story, key)
	for node: Node in place.get_children():
		if node is ScenePerformance and node.id == key:
			node.set_process(false)
			return node
	return null

func _body(place: Place, who: String) -> Node3D:
	return StagingCast.find(place, place.story.cast, who).body

func _flat(node: Node3D) -> Vector2:
	return Vector2(node.global_position.x, node.global_position.z)

func _decor(place: Place, point: Vector3) -> Array[Dictionary]:
	var capsule := CapsuleShape3D.new()
	capsule.radius = .24
	capsule.height = 1.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.transform = Transform3D(Basis(), point + Vector3.UP * .8)
	query.collision_mask = 1
	var skip: Array[RID] = [place.player.get_rid()]
	for member: Dictionary in place.story.cast.members: skip.append(member.body.get_rid())
	query.exclude = skip
	return place.get_world_3d().direct_space_state.intersect_shape(query, 8)

func _singles(place: Place) -> void:
	for who: String in ["owona", "mere_aya", "ndeye", "tano", "ahou"]:
		var count := 0
		for member: Dictionary in place.story.cast.members:
			if member.who == who and member.body.visible: count += 1
		assert_eq(count, 1, who + " sans double")

func _before_duel(place: Place, branch: Dictionary) -> void:
	_take(place, "autel_cachette").settle()
	_take(place, str(branch.avant)).settle()

func test_each_duel_is_followed_by_its_own_retreat_then_the_original_lines() -> void:
	for choice in 2:
		var branch: Dictionary = BRANCHES["montree" if choice == 0 else "cachee"]
		var flags := {}
		var runner := StoryRunner.new(StoryCatalog.shared().scene("ch3_06_autel"), flags, null, true)
		runner.start()
		for i in 60:
			if runner.current_kind() == "choix": break
			runner.advance()
		runner.choose(choice)
		var seen: Array[String] = []
		for i in 40:
			var step := runner.current()
			if step.is_empty(): break
			if step.get("evenement", "") == "combat": seen.append("combat " + str(step.groupe))
			if step.get("evenement", "") == "jeu_scene": seen.append(str(step.id))
			if step.has("texte"): seen.append(str(step.dit) + " " + str(step.texte).left(12))
			runner.advance()
		var duel := seen.find("combat " + str(branch.combat))
		assert_gt(duel, 0, "le duel d'origine")
		assert_eq(seen.slice(duel + 1, duel + 5), [str(branch.retrait), "owona (Il recule, ", "mere_aya Vous voyez b", "owona (Il regarde "])
		assert_eq(seen.count("autel_retrait_montree") + seen.count("autel_retrait_cachee"), 1, "un seul retrait")
		assert_eq(int(flags.get("allegeance.ndeye", 0)), 4 if choice == 0 else 0)
	for key: String in ["autel_retrait_montree", "autel_retrait_cachee"]:
		var spec: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).scenes[key]
		assert_false(bool(spec.actif), key + " : inactive dans les anciens lieux")
		assert_true(bool(spec.lieux.source_region.actif))

func test_owona_steps_back_bent_with_a_hand_on_his_flank_and_stays_so() -> void:
	for name_: String in BRANCHES:
		var branch: Dictionary = BRANCHES[name_]
		var place := await _place()
		_before_duel(place, branch)
		await wait_process_frames(3)
		var owona := _body(place, "owona")
		var start := _flat(owona)
		var gap := start.distance_to(_flat(place.player))
		var take := _take(place, str(branch.retrait))
		assert_not_null(take, name_)
		var pose: PerformancePose = take.actors.owona.pose
		take._apply(0.0)
		await wait_process_frames(3)
		var tall: float = pose.last_points.Head.y
		for i in int(float(take.spec.duree) * 10) + 1:
			take._apply(float(i) * .1)
			assert_true(_decor(place, owona.global_position).is_empty(), name_ + " : décor sous Owona à " + str(i))
			assert_gt(_flat(owona).distance_to(_flat(place.player)), gap - .05, name_ + " : il ne revient pas sur Sika")
		await wait_process_frames(4)
		var retreat := _flat(owona).distance_to(start)
		assert_between(retreat, .8, 1.5, name_ + " : recul court")
		assert_gt(_flat(owona).distance_to(_flat(place.player)), gap + .7, name_ + " : il s'écarte de Sika")
		assert_almost_eq(pose.contact_weight, 1.0, .01)
		assert_lt(float(pose.last_contact_error[branch.main]), .05, name_ + " : main posée")
		var hand: Vector3 = pose.last_points[str(branch.main) + "Hand"]
		var hips: Vector3 = pose.last_points.Hips
		var chest: Vector3 = pose.last_points.Spine2
		assert_between(hand.y, hips.y + .05, chest.y + .02, name_ + " : main au flanc, entre hanche et poitrine")
		var axis := hips.lerp(chest, clampf((hand.y - hips.y) / (chest.y - hips.y), 0.0, 1.0))
		assert_between(Vector2(hand.x - axis.x, hand.z - axis.z).length(), .12, .32, name_ + " : main contre le corps, pas dedans")
		assert_gt(tall - float(pose.last_points.Head.y), .06, name_ + " : buste abaissé")
		assert_lt(pose.last_foot_error, .03, name_ + " : pieds au sol")
		take.settle()
		await wait_process_frames(4)
		assert_true(take.actors.has("owona"), name_ + " : la posture tient pendant les répliques")
		assert_true((take.actors.owona.model as Node).has_meta("garde_pose"))
		assert_gt(tall - float(pose.last_points.Head.y), .06, name_ + " : pas de retour immédiat au neutre")
		place.free()

func test_his_men_gather_behind_him_and_each_line_keeps_an_authored_frame() -> void:
	for name_: String in BRANCHES:
		var branch: Dictionary = BRANCHES[name_]
		var place := await _place()
		_before_duel(place, branch)
		await wait_process_frames(3)
		var take := _take(place, str(branch.retrait))
		var owona := _body(place, "owona")
		var men: Array[Node3D] = [_body(place, "chercheur_a"), _body(place, "chercheur_b")]
		var from: Array[Vector2] = [_flat(men[0]), _flat(men[1])]
		take._apply(float(take.spec.duree))
		await wait_process_frames(4)
		var sika := _flat(place.player)
		for i in 2:
			assert_true(men[i].visible, name_ + " : soldat à l'image")
			assert_gt(_flat(men[i]).distance_to(from[i]), 2.0, name_ + " : il vient jusqu'à son chef")
			assert_between(_flat(men[i]).distance_to(_flat(owona)), .9, 3.2, name_ + " : regroupé près d'Owona")
			assert_gt(_flat(men[i]).distance_to(sika), _flat(owona).distance_to(sika), name_ + " : derrière lui, pas devant")
			assert_true(_decor(place, men[i].global_position).is_empty(), name_ + " : soldat hors du décor")
		assert_gt(_flat(men[0]).distance_to(_flat(men[1])), .8, name_ + " : pas l'un dans l'autre")
		for key: String in ["retrait", "aya", "aveu"]:
			var mark := take.get_node_or_null("Reperes/" + key)
			assert_not_null(mark, name_ + " : cadre " + key)
			if mark != null: assert_true(mark.has_meta("camera_insert"), name_ + " : cadre écrit " + key)
		place.free()
	var text := FileAccess.get_file_as_string("res://data/recit/scenes/ch3_06_autel.json")
	for key: String in ["retrait", "aya", "aveu"]:
		assert_eq(text.count('"objet": "%s"' % key), 1, "réplique d'après-duel cadrée : " + key)

func test_aya_walks_in_from_the_gate_and_stops_at_a_speaking_distance() -> void:
	for name_: String in BRANCHES:
		var branch: Dictionary = BRANCHES[name_]
		var place := await _place()
		var aya := _body(place, "mere_aya")
		assert_lt(_flat(aya).distance_to(GATE), .05, "Aya part de sa vraie place")
		var last := _flat(aya)
		var seen_walking := 0
		var take: ScenePerformance
		for key: String in ["autel_cachette", str(branch.avant), str(branch.retrait)]:
			take = _take(place, key)
			for i in int(float(take.spec.duree) * 10) + 1:
				take._apply(float(i) * .1)
				var now := _flat(aya)
				assert_lt(now.distance_to(last), .3, "%s %s : pas de saut ni de course à %d" % [name_, key, i])
				assert_true(_decor(place, aya.global_position).is_empty(), "%s %s : décor à %d" % [name_, key, i])
				for who: String in ["ndeye", "tano", "ahou", "owona"]:
					assert_gt(now.distance_to(_flat(_body(place, who))), .9, "%s %s : %s à %d" % [name_, key, who, i])
				assert_gt(now.distance_to(_flat(place.player)), .9)
				if key == str(branch.retrait) and take.camera != null and now.distance_to(last) > .02:
					var head := aya.global_position + Vector3.UP * 1.35
					var ray := PhysicsRayQueryParameters3D.create(take.camera.global_position, head, 1)
					if take.camera.is_position_in_frustum(head) and place.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
						seen_walking += 1
				last = now
			if key != str(branch.retrait): take.settle()
		assert_gt(seen_walking, 12, name_ + " : la caméra la montre en marche avant son portrait")
		var owona := _body(place, "owona")
		assert_between(_flat(aya).distance_to(_flat(owona)), 2.5, 4.0, name_ + " : distance de parole")
		var forward := Vector2(-sin(aya.rotation.y), -cos(aya.rotation.y))
		assert_gt(forward.dot((_flat(owona) - _flat(aya)).normalized()), .95, name_ + " : face à Owona")
		var eyes := aya.global_position + Vector3.UP * 1.35
		var sight := PhysicsRayQueryParameters3D.create(eyes, owona.global_position + Vector3.UP * 1.4, 1)
		assert_true(place.get_world_3d().direct_space_state.intersect_ray(sight).is_empty(), name_ + " : rien entre eux")
		_singles(place)
		place.free()

func test_a_saved_aftermath_resumes_in_place_without_reward_or_duel() -> void:
	for name_: String in BRANCHES:
		var branch: Dictionary = BRANCHES[name_]
		var place := await _place()
		place.state.flags["allegeance.ndeye"] = 4
		_before_duel(place, branch)
		_take(place, str(branch.retrait)).settle()
		await wait_process_frames(3)
		assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise), str(branch.retrait))
		var where := {"sika": place.player.global_position}
		for who: String in ["owona", "mere_aya"]: where[who] = _body(place, who).global_position
		var state := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8)).payload)
		var party := state.party.to_dict()
		place.free()
		var restored := await _place("source_region", state)
		for i in 2:
			ScenePerformance.restore(restored.story, "ch3_06_autel")
			await wait_process_frames(4)
			assert_lt(restored.player.global_position.distance_to(where.sika), .3, name_ + " : Sika")
			for who: String in ["owona", "mere_aya"]:
				assert_lt(_body(restored, who).global_position.distance_to(where[who]), .3, name_ + " : " + who)
			var takes := {}
			for node: Node in restored.get_children():
				if node is ScenePerformance and not node.is_queued_for_deletion():
					takes[node.id] = int(takes.get(node.id, 0)) + 1
					assert_null(node.camera, "aucune caméra de prise à la reprise")
			for key: String in takes: assert_eq(takes[key], 1, key + " une seule fois")
			assert_true(takes.has(str(branch.retrait)))
			_singles(restored)
			assert_eq(int(restored.state.flags["allegeance.ndeye"]), 4)
			assert_eq(restored.state.party.to_dict(), party)
			assert_false(restored.state.flags.has("combat." + str(branch.combat)), "aucun duel rejoué ni validé")
		restored.free()

func test_reduced_motion_settles_and_the_end_frees_everyone() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var place := await _place()
	_before_duel(place, BRANCHES.montree)
	var take := _take(place, "autel_retrait_montree")
	assert_false(take.playing)
	assert_null(take.camera)
	await wait_process_frames(3)
	assert_between(_flat(_body(place, "mere_aya")).distance_to(_flat(_body(place, "owona"))), 2.5, 4.0)
	place.story.scene_finished.emit("ch3_06_autel")
	await wait_process_frames(4)
	for node: Node in place.get_children(): assert_false(node is ScenePerformance, "les prises sont rangées")
	for who: String in ["owona", "mere_aya"]:
		assert_false(StagingCast.find(place, place.story.cast, who).model.has_meta("garde_pose"), who + " libre")
	assert_false(place.player.model.has_meta("garde_pose"))
	assert_true(place.camera_rig.camera.current)
	place.free()
	var legacy := await _place("cour_novices")
	var position := legacy.player.position
	for key: String in ["autel_retrait_montree", "autel_retrait_cachee"]: assert_null(_take(legacy, key))
	assert_eq(legacy.player.position, position)
	legacy.free()


func test_his_other_hand_crosses_to_the_wound_on_the_side_the_camera_sees() -> void:
	for branch: Dictionary in BRANCHES.values():
		var spec: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).scenes[str(branch.retrait)]
		var hold: Dictionary = spec.contacts.owona
		assert_true(hold.has("Left") and hold.has("Right"), "les deux mains tiennent le flanc")
		assert_eq(str(hold.Right.os), "Spine1")
		assert_gt(float(hold.Right.decalage[1]), float(hold.Left.decalage[1]), "sous les côtes, plus haut que la hanche")
		assert_true(bool(hold.Right.get("coude_serre", false)), "le coude ne sort pas")
