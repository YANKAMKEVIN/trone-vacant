extends GutTest
## Chapitre 4 : le capitaine Ewané, ses soldats et les hommes de Kossa sont à l'image pendant sa
## scène ; au rempart de Kossa, Sika se place bras ouverts devant l'enfant. Aucun bonus, aucun combat.
const EWANE := {"ch4.etape": "siege", "combat.siege_1": true, "combat.siege_2": true}
const REMPART := {"ch4.etape": "rempart", "recit.ch4_03_kossa": true}
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
	previous_flags = HeroNames.flags
	previous_reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
	HeroNames.flags = previous_flags
	Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(flags: Dictionary, at: Vector2, scene: String) -> Place:
	var state := Boot.debug_state("chapitre4_region")
	state.place = "source_region"
	for key: String in flags: state.flags[key] = flags[key]
	state.position = Vector3(at.x, RoomLayout.load_place("source_region").ground_y(at.x, at.y), at.y)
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
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene(scene), state.flags)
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

func _end(take: ScenePerformance) -> void:
	take._apply(float(take.spec.duree))
	await wait_process_frames(4)

func test_the_scene_plays_its_takes_around_the_original_lines_and_fight() -> void:
	for choice in 2:
		var flags := {}
		var runner := StoryRunner.new(StoryCatalog.shared().scene("ch4_07_ewane"), flags, null, true)
		runner.start()
		var seen: Array[String] = []
		for i in 60:
			var step := runner.current()
			if step.is_empty(): break
			if runner.current_kind() == "choix":
				runner.choose(choice)
				continue
			if step.get("evenement", "") == "combat": seen.append("combat " + str(step.groupe))
			if step.get("evenement", "") == "jeu_scene": seen.append(str(step.id))
			if step.has("texte"): seen.append(str(step.dit) + " " + str(step.texte).left(10))
			runner.advance()
		assert_eq(seen.slice(0, 2), ["chemin_ewane_parle", "ewane Novice. Je"])
		var fight := seen.find("combat ewane")
		assert_gt(fight, 4, "le combat d'origine")
		assert_eq(seen[fight + 1], "chemin_ewane_genou")
		assert_eq(seen.count("chemin_ewane_repart"), 1 if choice == 0 else 0)
		assert_eq(seen.count("chemin_ewane_livre"), 0 if choice == 0 else 1)
		assert_true(bool(flags.get("trace.misericorde" if choice == 0 else "trace.durete", false)), "trace du choix inchangée")
		assert_eq(str(flags.get("ch4.etape", "")), "depart")
	for key: String in ["chemin_ewane_parle", "chemin_ewane_genou", "chemin_ewane_repart", "chemin_ewane_livre", "kossa_rempart_devant"]:
		var spec: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).scenes[key]
		assert_false(bool(spec.actif), key + " : inactive dans les anciens lieux")
		assert_true(bool(spec.lieux.source_region.actif))

func test_ewane_comes_down_with_two_soldiers_and_faces_sika_on_level_ground() -> void:
	var place := await _place(EWANE, Vector2(34.6, 34), "ch4_07_ewane")
	var ewane := _body(place, "ewane")
	assert_not_null(ewane, "Ewané a un corps")
	var from := _flat(ewane)
	var take := _take(place, "chemin_ewane_parle")
	await _end(take)
	var sika := _flat(place.player)
	assert_gt(_flat(ewane).distance_to(from), 4.0, "il descend le chemin")
	assert_between(_flat(ewane).distance_to(sika), 2.8, 4.5, "distance de parole")
	assert_lt(absf(ewane.global_position.y - place.player.global_position.y), .3, "même niveau : pas de plongée")
	for who: String in ["soldat_ewane_a", "soldat_ewane_b"]:
		var man := _body(place, who)
		assert_true(man.visible, who)
		assert_gt(_flat(man).distance_to(sika), _flat(ewane).distance_to(sika) + .8, who + " derrière son capitaine")
		assert_lt(_flat(man).distance_to(_flat(ewane)), 3.0)
	for key: String in ["ewane", "face", "casque"]:
		assert_true(take.get_node("Reperes/" + key).has_meta("camera_insert"), "cadre écrit " + key)
	place.free()

func test_ewane_kneels_and_the_men_of_kossa_come_up_beside_him() -> void:
	var place := await _place(EWANE, Vector2(34.6, 34), "ch4_07_ewane")
	var first := _take(place, "chemin_ewane_parle")
	await _end(first)
	var tall: float = first.actors.ewane.pose.last_points.Head.y
	first.settle()
	var men: Array[Node3D] = [_body(place, "villageois"), _body(place, "villageois_b")]
	var from: Array[Vector2] = [_flat(men[0]), _flat(men[1])]
	var take := _take(place, "chemin_ewane_genou")
	await _end(take)
	var ewane := _body(place, "ewane")
	var sika := _flat(place.player)
	assert_gt(tall - float(take.actors.ewane.pose.last_points.Head.y), .35, "à genoux")
	for i in 2:
		assert_gt(_flat(men[i]).distance_to(from[i]), 3.0, "l'homme de Kossa monte")
		# Ils viennent à hauteur du capitaine : au second plan, un soldat les masquait à demi.
		assert_gt(_flat(men[i]).distance_to(sika), 3.0, "sans dépasser le capitaine")
		assert_lt(_flat(men[i]).distance_to(_flat(ewane)), 3.2, "à hauteur du capitaine")
		for guard: String in ["soldat_ewane_a", "soldat_ewane_b"]:
			assert_gt(_flat(men[i]).distance_to(_flat(_body(place, guard))), 1.2, "dégagé de " + guard)
	for key: String in ["genou", "cle", "hommes"]:
		assert_true(take.get_node("Reperes/" + key).has_meta("camera_insert"), "cadre écrit " + key)
	place.free()

func test_each_ending_moves_ewane_away_from_sika() -> void:
	for key: String in ["chemin_ewane_repart", "chemin_ewane_livre"]:
		var place := await _place(EWANE, Vector2(34.6, 34), "ch4_07_ewane")
		var first := _take(place, "chemin_ewane_parle")
		await _end(first)
		first.settle()
		var second := _take(place, "chemin_ewane_genou")
		await _end(second)
		second.settle()
		var ewane := _body(place, "ewane")
		var before := _flat(ewane).distance_to(_flat(place.player))
		var take := _take(place, key)
		await _end(take)
		assert_gt(_flat(ewane).distance_to(_flat(place.player)), before + 3.0, key + " : il s'éloigne")
		if key == "chemin_ewane_livre":
			for who: String in ["villageois", "villageois_b"]:
				assert_lt(_flat(_body(place, who)).distance_to(_flat(ewane)), 1.6, who + " l'encadre")
		place.free()

func test_sika_stands_arms_open_between_the_child_and_the_spear() -> void:
	var place := await _place(REMPART, Vector2(97, 47.6), "ch4_05_rempart")
	var child := _flat(_body(place, "villageois"))
	var take := _take(place, "kossa_rempart_devant")
	await _end(take)
	var sika := _flat(place.player)
	var soldier := _flat(_body(place, "soldat_lance"))
	assert_lt(sika.distance_to(child), 1.8, "tout près de l'enfant")
	assert_lt(sika.distance_to(child) + sika.distance_to(soldier), child.distance_to(soldier) + .25, "sur la ligne enfant-soldat")
	assert_between(sika.distance_to(soldier), 1.8, 3.6, "le soldat s'est avancé")
	var points: Dictionary = take.hero.pose.last_points
	assert_gt((points.LeftHand as Vector3).distance_to(points.RightHand), .8, "bras ouverts")
	for key: String in ["devant", "protegee"]:
		assert_true(take.get_node("Reperes/" + key).has_meta("camera_insert"), "cadre écrit " + key)
	place.free()

func test_after_the_fight_both_soldiers_run_from_the_village() -> void:
	var place := await _place(REMPART, Vector2(97, 47.6), "ch4_05_rempart")
	var first := _take(place, "kossa_rempart_devant")
	await _end(first)
	first.settle()
	var hold := _take(place, "kossa_rempart_tient")
	await _end(hold)
	assert_gt((hold.hero.pose.last_points.LeftHand as Vector3).distance_to(hold.hero.pose.last_points.RightHand), .8, "elle tient sa place, bras ouverts")
	hold.settle()
	var men: Array[Node3D] = [_body(place, "soldat_lance"), _body(place, "soldat_lance_b")]
	var from: Array[float] = [_flat(men[0]).distance_to(_flat(place.player)), _flat(men[1]).distance_to(_flat(place.player))]
	var take := _take(place, "kossa_rempart_fuite")
	await _end(take)
	for i in 2:
		assert_gt(_flat(men[i]).distance_to(_flat(place.player)), from[i] + 4.0, "le soldat s'enfuit")
	assert_lt((take.hero.pose.last_points.LeftHand as Vector3).distance_to(take.hero.pose.last_points.RightHand), .8, "elle a baissé les bras")
	for key: String in ["ndeye", "apres"]:
		assert_true(take.get_node("Reperes/" + key).has_meta("camera_insert"), "cadre écrit " + key)
	place.free()

func test_the_rampart_scene_keeps_its_lines_fragment_fight_and_unlock() -> void:
	var flags := {}
	var runner := StoryRunner.new(StoryCatalog.shared().scene("ch4_05_rempart"), flags, null, true)
	runner.start()
	var seen: Array[String] = []
	for i in 60:
		var step := runner.current()
		if step.is_empty(): break
		if step.has("evenement"):
			var tag := str(int(step.fragment)) if step.has("fragment") else str(step.get("id", step.get("groupe", "")))
			seen.append(str(step.evenement) + " " + tag)
		runner.advance()
	assert_eq(seen, ["jeu_scene kossa_rempart_tribut", "jeu_scene kossa_rempart_menace", "jeu_scene kossa_rempart_devant", "reve 3", "jeu_scene kossa_rempart_tient", "combat soldats_kossa", "jeu_scene kossa_rempart_fuite"])
	assert_true(bool(flags.get("deblocage.voie.rempart", false)))
	assert_eq(str(flags.get("ch4.etape", "")), "tombeau")

func test_the_soldier_holds_a_real_spear_and_lowers_it_before_sika_steps_in() -> void:
	var place := await _place(REMPART, Vector2(97, 47.6), "ch4_05_rempart")
	var rest := _take(place, "kossa_rempart_tribut")
	rest.settle()
	await wait_process_frames(2)
	var soldier: Dictionary = StagingCast.find(place, place.story.cast, "soldat_lance")
	var holders := (soldier.skeleton as Skeleton3D).find_children("Porte_lance_soldat", "", false, false)
	assert_eq(holders.size(), 1, "une seule lance, dans sa main")
	var spear := (holders[0] as Node3D).get_child(0) as Node3D
	assert_gt(absf(spear.global_basis.y.normalized().y), .8, "au repos, la hampe est dressée")
	var threat := _take(place, "kossa_rempart_menace")
	threat.settle()
	await wait_process_frames(2)
	holders = (soldier.skeleton as Skeleton3D).find_children("Porte_lance_soldat", "", false, false)
	assert_eq(holders.size(), 1, "la même lance passe d'une prise à l'autre")
	spear = (holders[0] as Node3D).get_child(0) as Node3D
	var shaft := spear.global_basis.y.normalized()
	assert_lt(absf(shaft.y), .45, "abaissée, la hampe est presque à l'horizontale")
	var child := Vector3(92.6, spear.global_position.y, 52.0) - spear.global_position
	assert_gt(absf(shaft.dot(child.normalized())), .8, "elle vise l'enfant")
	for who: String in ["ndeye", "tano"]:
		assert_false(StagingCast.find(place, place.story.cast, who).is_empty(), who + " a un corps au rempart")
	place.free()

