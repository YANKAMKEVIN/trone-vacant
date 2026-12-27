extends GutTest
## Le premier Soin dans la Gorge : la cueillette, le dernier chien, la chute de Ndèye, la
## lueur aux mains de Sika, la fuite et les deux retours. Les gestes n'offrent ni bonus ni combat.
const TAKES := ["gorge_cueillette", "gorge_tano_alerte", "gorge_dernier_chien", "gorge_soin_contact", "gorge_premier_soin",
	"gorge_sika_fuit", "gorge_sika_revient", "gorge_ndeye_retrouve", "gorge_remontee"]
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
	state.flags["ch3.etape"] = "gorge"
	if saved == null:
		state.position = Vector3(-98, 0, 93) if room == "source_region" else Vector3(0, 0, 6)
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
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"), state.flags)
	place.story.cast.refresh()
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	ScenePerformance.play(place.story, key)
	for node: Node in place.get_children():
		if node is ScenePerformance and node.id == key:
			node.set_process(false)
			return node
	return null

func _flat(node: Node3D) -> Vector2:
	return Vector2(node.global_position.x, node.global_position.z)

func _singles(place: Place) -> void:
	for who: String in ["ndeye", "tano"]:
		var count := 0
		for member: Dictionary in place.story.cast.members:
			if member.who == who and member.body.visible: count += 1
		assert_eq(count, 1, who + " sans double")

func _named(root: Node, name_: String) -> Array:
	return root.find_children(name_ + "*", "", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())

func _baskets(place: Place) -> Array:
	var found: Array = []
	for take: Node in place.get_children():
		if take is ScenePerformance and take.objects.has("panier") and is_instance_valid(take.objects.panier.node):
			found.append(take.objects.panier.node)
	return found

func test_the_takes_frame_the_existing_lines_without_touching_fights_or_rewards() -> void:
	var steps: Array = StoryCatalog.shared().scene("ch3_04_soin").steps
	var order: Array[String] = []
	for step: Dictionary in steps:
		if step.get("evenement", "") == "jeu_scene": order.append("prise:" + str(step.id))
		elif step.get("evenement", "") == "combat": order.append("combat:" + str(step.groupe))
		elif step.get("evenement", "") == "reve": order.append("reve")
		elif step.has("choix"): order.append("choix")
		elif step.has("pose") and step.pose.has("deblocage.voie.soin"): order.append("deblocage")
		elif step.has("ajoute"): order.append("bonus")
	assert_eq(order, ["prise:gorge_groupe_soin", "prise:gorge_cueillette", "prise:gorge_tano_alerte", "combat:meute_1",
		"prise:gorge_dernier_chien", "reve", "deblocage", "prise:gorge_soin_contact", "prise:gorge_premier_soin", "prise:gorge_sika_fuit", "choix",
		"bonus", "prise:gorge_sika_revient", "prise:gorge_ndeye_retrouve", "combat:meute_2", "prise:gorge_remontee"])
	var scenes: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).scenes
	for key: String in TAKES:
		assert_false(bool(scenes[key].get("actif", true)), key + " reste éteinte dans les anciens lieux")
		assert_true(bool(scenes[key].lieux.source_region.actif), key)
		assert_false(scenes[key].has("pose"), "une prise ne pose aucun drapeau")

func test_each_branch_plays_only_its_own_return_and_keeps_its_reward() -> void:
	for choice in 2:
		var flags := {}
		var runner := StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"), flags)
		runner.start()
		var seen: Array[String] = []
		for i in 120:
			if runner.finished: break
			var step := runner.current()
			if step.get("evenement", "") == "jeu_scene": seen.append(str(step.id))
			if runner.current_kind() == "choix": runner.choose(choice)
			else: runner.advance()
		assert_true(runner.finished)
		assert_eq(seen.has("gorge_sika_revient"), choice == 0)
		assert_eq(seen.has("gorge_ndeye_retrouve"), choice == 1)
		assert_eq(seen.back(), "gorge_remontee")
		assert_eq(int(flags.get("allegeance.ndeye", 0)), 3 if choice == 0 else 0)

func test_ndeye_gathers_with_one_real_basket_and_the_old_gorge_is_untouched() -> void:
	var place := await _place()
	var party := place.state.party.to_dict()
	var take := _take(place, "gorge_cueillette")
	take._apply(6.2)
	await wait_process_frames(4)
	var basket: Node3D = take.objects.panier.node
	var ndeye: Dictionary = take.actors.ndeye
	assert_almost_eq(basket.global_position.y, place.layout.ground_y(basket.global_position.x, basket.global_position.z), .01)
	assert_almost_eq(PropPlacer.bounds(basket).size.y * basket.scale.y, .34, .02, "un panier à taille de main")
	assert_lt(_flat(basket).distance_to(_flat(ndeye.body)), 1.0, "le panier est à portée de Ndèye")
	assert_lt(float(ndeye.pose.last_contact_error.get("Right", 1.0)), .15, "la main atteint les herbes")
	take.settle()
	var alert := _take(place, "gorge_tano_alerte")
	alert.settle()
	await wait_process_frames(3)
	assert_eq(_baskets(place).size(), 1, "un seul panier")
	assert_eq(place.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool:
		return n.owner != null and str(n.owner.scene_file_path).ends_with("paniers.glb") and not n.owner.get_parent().is_queued_for_deletion()).size(),
		alert.objects.panier.node.find_children("*", "MeshInstance3D", true, false).size(), "aucun panier fantôme dans la scène")
	assert_false(take.objects.has("panier"), "la prise suivante reprend le même panier")
	var tano: Node3D = alert.actors.tano.body if alert.actors.has("tano") else StagingCast.find(place, place.story.cast, "tano").body
	var danger := Vector3(-105.5, tano.global_position.y, 97.5) - tano.global_position
	assert_gt((-tano.global_basis.z).dot(danger.normalized()), .9, "Tano fait face à la grotte, où la meute surgit")
	_singles(place)
	assert_eq(place.state.party.to_dict(), party)
	place.free()
	var legacy := await _place("gorge_echos")
	for key: String in TAKES: assert_null(_take(legacy, key), key)
	legacy.free()

func test_the_last_dog_reaches_ndeye_who_stands_between_it_and_sika() -> void:
	var place := await _place()
	var take := _take(place, "gorge_dernier_chien")
	take._apply(0.2)
	await wait_process_frames(3)
	var dog: CharacterModel = take.objects.chien.node
	var ndeye: Node3D = take.actors.ndeye.body
	assert_true(dog.visible)
	assert_gt(_flat(dog).distance_to(_flat(place.player)), 4.0, "la menace vient de loin, vers Sika")
	assert_gt(_flat(ndeye).distance_to(_flat(place.player)), 1.5, "Ndèye n'est pas encore devant elle")
	take._apply(2.45)
	await wait_process_frames(3)
	var to_dog := _flat(dog) - _flat(place.player)
	var to_ndeye := _flat(ndeye) - _flat(place.player)
	assert_gt(to_ndeye.normalized().dot(to_dog.normalized()), .8, "Ndèye est sur le trajet du chien")
	assert_lt(to_ndeye.length(), to_dog.length())
	assert_between(_flat(dog).distance_to(_flat(ndeye)), .45, 1.0, "contact sans traverser le corps")
	assert_gt(_flat(ndeye).distance_to(_flat(place.player)), .7, "Ndèye ne traverse pas Sika")
	# Le chien a bondi : il tient l'avant-bras, avant-train levé, et ne retombe qu'après la morsure.
	var lift := dog.position.y - place.layout.ground_y(dog.position.x, dog.position.z)
	assert_between(lift, .2, .5, "le chien est accroché au bras, en l'air")
	assert_gt(dog.rotation.x, deg_to_rad(25.0), "avant-train levé vers l'avant-bras")
	take._apply(3.3)
	assert_almost_eq(dog.position.y, place.layout.ground_y(dog.position.x, dog.position.z), .02, "il retombe sur ses pattes")
	take._apply(2.45)
	take.settle()
	await wait_process_frames(3)
	assert_false(dog.visible, "le chien a fui")
	assert_eq(_named(place, "Bete_chien").size(), 1)
	var tano: Node3D = take.actors.tano.body
	assert_lt(_flat(tano).distance_to(_flat(ndeye)), 1.3, "Tano est accouru près d'elle")
	_singles(place)
	assert_false(place.state.flags.get("deblocage.voie.soin", false), "le geste ne débloque rien")
	place.free()

func test_the_glow_waits_for_the_story_and_stays_small_under_real_hands() -> void:
	var place := await _place()
	assert_eq(place.player.hero, "sika")
	var locked := _take(place, "gorge_soin_contact")
	locked._apply(6.6)
	await wait_process_frames(3)
	assert_false(locked.objects.has("lueur"), "aucune lueur avant le déblocage du récit")
	place.free()
	place = await _place()
	place.state.flags["deblocage.voie.soin"] = true
	var party := place.state.party.to_dict()
	var take := _take(place, "gorge_soin_contact")
	take.playing = true
	take._apply(6.6)
	await wait_process_frames(4)
	take._apply(6.6)
	var glow: Dictionary = take.objects.lueur
	var light: OmniLight3D = glow.light
	assert_between(light.light_energy, .3, 1.0, "une lueur, pas un éclat")
	assert_lte(light.omni_range, 1.2)
	assert_false(light.shadow_enabled)
	var hands: Dictionary = take.hero.pose.last_points
	var wound: Vector3 = (glow.node as Node3D).global_position
	for side: String in ["LeftHand", "RightHand"]:
		assert_lt((hands[side] as Vector3).distance_to(wound), .3, side + " près de la plaie")
	var sika_head: Vector3 = hands["Head"] if hands.has("Head") else take.hero.pose.last_face
	assert_gt(sika_head.distance_to(wound), light.omni_range * .35, "le visage reste hors du cœur de la lueur")
	assert_lt(sika_head.y - place.player.global_position.y, 1.1, "Sika s'est abaissée")
	take.settle()
	var recovery := _take(place, "gorge_premier_soin")
	recovery.settle()
	await wait_seconds(.8)
	var ndeye_pose: PerformancePose = recovery.actors.ndeye.pose
	assert_gt((ndeye_pose.last_points["Head"] as Vector3).y - (ndeye_pose.last_points["Hips"] as Vector3).y, .3, "Ndèye s'est redressée")
	assert_eq(place.state.party.to_dict(), party)
	assert_false(place.state.flags.has("allegeance.ndeye"))
	place.free()

func test_the_bite_marks_one_forearm_and_the_heal_closes_that_same_mark() -> void:
	var place := await _place()
	place.state.flags["deblocage.voie.soin"] = true
	var bite := _take(place, "gorge_dernier_chien")
	bite.playing = true
	for at: float in [2.0, 5.0]:
		bite._apply(at)
		await wait_process_frames(3)
		bite._apply(at)
		var mark: Node3D = bite.objects.morsure.node
		assert_eq(mark.visible, at > 3.3, "la trace n'existe qu'après la morsure (%.1f s)" % at)
	var fallen: PerformancePose = bite.actors.ndeye.pose
	var ground := place.layout.ground_y(-97.75, 96.95)
	assert_lt((fallen.last_points["Head"] as Vector3).y - ground, .5, "Ndèye est à terre, sur le flanc")
	var forearm := (fallen.last_points["RightForeArm"] as Vector3).lerp(fallen.last_points["RightHand"], .5)
	assert_lt((bite.objects.morsure.node as Node3D).global_position.distance_to(forearm), .08, "la trace est sur l'avant-bras mordu")
	assert_true(bite.get_node("Reperes/chute").has_meta("camera_insert"), "la réplique de la chute garde le cadre de la prise")
	bite.playing = false
	bite.settle()
	var heal := _take(place, "gorge_soin_contact")
	heal.playing = true
	for at: float in [5.0, 6.6]:
		heal._apply(at)
		await wait_process_frames(4)
		heal._apply(at)
	var lying: PerformancePose = heal.actors.ndeye.pose
	forearm = (lying.last_points["RightForeArm"] as Vector3).lerp(lying.last_points["RightHand"], .5)
	assert_lt((heal.objects.lueur.node as Node3D).global_position.distance_to(forearm), .1, "la lueur naît sur la plaie, pas à côté des mains")
	for side: String in ["LeftHand", "RightHand"]:
		assert_lt((heal.hero.pose.last_points[side] as Vector3).distance_to(forearm), .16, side + " posée sur l'avant-bras")
	heal._apply(8.4)
	await wait_process_frames(2)
	heal._apply(8.4)
	assert_false((heal.objects.morsure.node as Node3D).visible, "le Soin a refermé la trace")
	assert_true(heal.get_node("Reperes/soin").has_meta("camera_insert"), "la réplique du Soin garde les trois corps entiers")
	heal.playing = false
	heal.settle()
	place.free()

func test_sika_really_reaches_the_ferns_then_each_return_is_physical() -> void:
	for branch: String in ["gorge_sika_revient", "gorge_ndeye_retrouve"]:
		var place := await _place()
		place.state.flags["deblocage.voie.soin"] = true
		var flight := _take(place, "gorge_sika_fuit")
		flight._apply(0.0)
		var start := _flat(place.player)
		flight.settle()
		await wait_process_frames(3)
		var ndeye: Node3D = flight.actors.ndeye.body
		assert_gt(_flat(place.player).distance_to(start), 5.0, "Sika a vraiment quitté Ndèye")
		assert_gt(place.player.global_position.z, 103.0, "elle est dans les fougères de la paroi")
		assert_gt(_flat(place.player).distance_to(_flat(ndeye)), 5.0)
		assert_lt(_flat(place.player).distance_to(Vector2(-97.7, 104.1)), .6, "elle est dans la touffe, pas à côté")
		assert_lt((flight.hero.pose.last_points["Head"] as Vector3).y - place.player.global_position.y, .8, "accroupie : les frondes lui arrivent aux épaules")
		var back := _take(place, branch)
		back.settle()
		await wait_process_frames(3)
		ndeye = back.actors.ndeye.body
		assert_between(_flat(place.player).distance_to(_flat(ndeye)), .7, 2.6, branch + " : les deux se retrouvent sans se traverser")
		if branch == "gorge_sika_revient":
			assert_lt(place.player.global_position.z, 100.5, "Sika est revenue jusqu'à elle")
		else:
			assert_gt(ndeye.global_position.z, 102.5, "Ndèye est venue jusqu'aux fougères")
			assert_gt(place.player.global_position.z, 103.0, "Sika n'a pas bougé")
		_singles(place)
		assert_false(place.state.flags.has("allegeance.ndeye"), "le bonus vient du récit, pas de la prise")
		place.free()

func test_saved_tableaux_resume_in_place_without_replaying_anything() -> void:
	for key: String in ["gorge_dernier_chien", "gorge_soin_contact", "gorge_premier_soin", "gorge_sika_fuit", "gorge_sika_revient", "gorge_ndeye_retrouve"]:
		var place := await _place()
		place.state.flags.merge({"deblocage.voie.soin": true, "allegeance.ndeye": 3}, true)
		_take(place, key).settle()
		await wait_process_frames(3)
		assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise), key)
		var hero := place.player.position
		var where := {}
		for who: String in ["ndeye", "tano"]: where[who] = StagingCast.find(place, place.story.cast, who).body.global_position
		var state := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8)).payload)
		var party := state.party.to_dict()
		place.free()
		var restored := await _place("source_region", state)
		ScenePerformance.restore(restored.story, "ch3_04_soin")
		await wait_process_frames(4)
		assert_lt(restored.player.position.distance_to(hero), .3, key + " : Sika reprend à sa place")
		for who: String in ["ndeye", "tano"]:
			var body: Node3D = StagingCast.find(restored, restored.story.cast, who).body
			assert_lt(body.global_position.distance_to(where[who]), .3, key + " : " + who)
		_singles(restored)
		assert_eq(_baskets(restored).size(), 1, "un seul panier")
		for dog: Node in _named(restored, "Bete_chien"): assert_false((dog as Node3D).visible, "aucun chien ne revient")
		for node: Node in restored.get_children():
			if node is ScenePerformance:
				assert_null(node.camera, "aucune caméra de prise à la reprise")
				assert_false(node.playing)
				if key == "gorge_premier_soin" and node.id == key:
					assert_eq(float(node.hero.pose.contact_weight),0.0,"l’ancienne clé reprend toujours après le retrait")
					assert_gt((node.actors.ndeye.pose.last_points.Head as Vector3).y-restored.layout.ground_y(-97.75,96.95),.5,"ancienne sauvegarde : Ndèye reste assise")
		assert_eq(int(restored.state.flags["allegeance.ndeye"]), 3)
		assert_eq(restored.state.party.to_dict(), party)
		restored.free()

func test_reduced_motion_settles_every_take_and_the_end_frees_poses_and_props() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var place := await _place()
	place.state.flags["deblocage.voie.soin"] = true
	for key: String in ["gorge_cueillette", "gorge_tano_alerte", "gorge_dernier_chien", "gorge_soin_contact", "gorge_premier_soin", "gorge_sika_fuit", "gorge_sika_revient", "gorge_remontee"]:
		var take := _take(place, key)
		assert_not_null(take, key)
		assert_false(take.playing, key + " ne s'anime pas")
		assert_null(take.camera, key + " sans caméra")
	await wait_process_frames(3)
	var tano: Dictionary = StagingCast.find(place, place.story.cast, "tano")
	assert_eq((tano.skeleton as Skeleton3D).find_children("Porte_panier", "", false, false).size(), 1, "Tano porte le panier")
	assert_false(place.player.model.has_meta("garde_pose"), "Sika est rendue au joueur")
	place.story.scene_finished.emit("ch3_04_soin")
	await wait_process_frames(4)
	for node: Node in place.get_children(): assert_false(node is ScenePerformance, "les prises sont rangées")
	assert_eq(_named(place, "Bete_chien").size(), 0)
	assert_eq((tano.skeleton as Skeleton3D).find_children("Porte_panier", "", false, false).size(), 0)
	for who: String in ["ndeye", "tano"]:
		assert_false(StagingCast.find(place, place.story.cast, who).model.has_meta("garde_pose"), who + " libre")
	assert_true(place.camera_rig.camera.current, "la caméra du jeu a repris")
	_singles(place)
	place.free()


func test_the_palms_stay_on_the_wound_and_the_recovery_keeps_a_real_support() -> void:
	var place := await _place()
	place.state.flags["deblocage.voie.soin"] = true
	var care := _take(place,"gorge_soin_contact")
	care._apply(6.6)
	await wait_process_frames(8)
	for side: String in ["Left","Right"]:
		var pose: PerformancePose = care.hero.pose
		var palm := PerformanceReach.palm(place.player.model.skeleton,side+"Hand")
		assert_lt((palm.center as Vector3).distance_to(pose._target(pose.contacts[side])),.025)
		var points: Dictionary = care.actors.ndeye.pose.last_points
		var along := ((points.RightHand as Vector3)-(points.RightForeArm as Vector3)).normalized()
		var normal := (Vector3.UP-along*Vector3.UP.dot(along)).normalized()
		assert_gt((palm.basis as Basis).y.dot(normal),.97,"la paume suit la surface de l’avant-bras")
	care.settle()
	await wait_process_frames(6)
	assert_false((care.actors.ndeye.model as CharacterModel).player.is_playing(),"le repos debout ne déplace pas la patiente couchée")
	assert_eq(float(care.hero.pose.contact_weight),1.0,"le soin reste tenu sous sa réplique")
	var recovery := _take(place,"gorge_premier_soin")
	for at: float in [.6,1.2,2.4,4.8]:
		recovery._apply(at)
		await wait_process_frames(8)
		var pose: PerformancePose = recovery.actors.ndeye.pose
		var ground := place.layout.ground_y(-97.75,96.95)
		assert_lt((pose.last_points.Hips as Vector3).y-ground,.31,"pas de bassin suspendu pendant le roulement")
		if at < 3.3:
			assert_lt(float(pose.last_contact_error.Left),.025,"la paume gauche soutient le relevé")
			assert_almost_eq(rad_to_deg((recovery.actors.ndeye.body as Node3D).rotation.y),-48.,.01,"le pivot attend que le bassin soit assis")
		else:
			assert_eq(pose.contact_weight,0.0,"la main se libère avant le pivot assis")
			assert_lt(pose.last_gaze_error,20.0,"Ndèye se tourne vers sa soigneuse")
	recovery.settle()
	assert_eq(float(recovery.hero.pose.contact_weight),0.0,"les mains sont retirées avant la suite")
	var before: Transform3D = recovery.actors.ndeye.body.transform
	var flight := _take(place,"gorge_sika_fuit")
	flight._apply(0.0)
	assert_eq(flight.actors.ndeye.body.transform,before,"aucun pivot ni glissement au raccord suivant")
	for at: float in [3.1,4.0]:
		flight._apply(at)
		await wait_process_frames(8)
		assert_lt(float(flight.actors.tano.pose.last_gaze_error),20.0,"Tano suit Sika sans lui tourner le dos avant son départ")
	var face := FaceLife.of(place.player.model)
	assert_not_null(face)
	assert_gt(float(face._mood.get("sourcils",0.0)),.5,"la peur écrite se joue sur le vrai visage de Sika")
	var model: CharacterModel = flight.actors.ndeye.model
	place.story.scene_finished.emit("ch3_04_soin")
	await wait_process_frames(4)
	assert_true(model.player.is_playing(),"le repos animé revient à la fin de la scène")
	assert_true(face._mood.is_empty(),"aucune peur de prise ne reste forcée après la scène")
	place.free()
