extends GutTest
## Les témoins des captures de dialogue (`data/capture/dialogues.json`) désignent une scène et un
## lieu qui existent, et aucun ne peut lancer un combat que personne ne finirait.

const Witnesses := preload("res://tools/capture/dialogue_witnesses.gd")


func test_every_witness_names_an_existing_scene_and_its_place() -> void:
	var labels: Array[String] = []
	for witness: Dictionary in Witnesses.load_all():
		var label := Witnesses.label_of(witness)
		assert_false(labels.has(label), "%s : nom unique" % label)
		labels.append(label)
		var known := StoryCatalog.shared().has_scene(str(witness.scene))
		assert_true(known, "%s : la scène existe" % label)
		assert_false(RoomLayout.load_place(str(witness.lieu), "").id.is_empty(), "%s : le lieu existe" % label)
		if known:
			var place := StoryCatalog.shared().scene(str(witness.scene)).place
			assert_eq(str(witness.lieu), place if place != "" else str(witness.lieu), "%s : lieu de la scène" % label)
	assert_gt(labels.size(), 0)


## Suit la scène avec les drapeaux du témoin et le premier choix, comme l'outil.
func test_no_witness_can_start_a_fight() -> void:
	for witness: Dictionary in Witnesses.load_all():
		var runner := StoryRunner.new(StoryCatalog.shared().scene(str(witness.scene)),
			(witness.drapeaux as Dictionary).duplicate())
		var step := runner.start()
		var lines := 0
		var guard := 0
		while not runner.finished and guard < 100 and lines < int(witness.get("lignes", 6)):
			guard += 1
			if StoryScene.kind_of(step) in ["dit", "choix"]:
				lines += 1
				if lines >= int(witness.get("lignes", 6)):
					break
			if str(step.get("evenement", "")) == "combat":
				assert_true((witness.drapeaux as Dictionary).get("combat.%s" % step.groupe, false),
					"%s : combat %s ni gagné ni évité" % [Witnesses.label_of(witness), step.groupe])
			step = runner.choose(0) if runner.current_kind() == "choix" else runner.advance()
		assert_gt(lines, int(witness.get("depuis", 0)), "%s : des répliques" % Witnesses.label_of(witness))


## Quatre planches montraient le carton du chapitre à la place de la scène.
func test_no_witness_has_a_chapter_card_to_play_over_it() -> void:
	for witness: Dictionary in Witnesses.load_all():
		assert_eq(ChapterCards.due(Witnesses.state_for(witness).flags), "",
			"%s : carton de chapitre tenu pour vu" % Witnesses.label_of(witness))


## La scène d'arrivée du lieu, pas encore vue, passerait avant celle du témoin.
func test_no_other_arrival_scene_comes_first() -> void:
	for witness: Dictionary in Witnesses.load_all():
		for trigger: Dictionary in StoryCatalog.triggers(str(witness.lieu)):
			if not trigger.get("arrivee", false) or str(trigger.recit) == str(witness.scene):
				continue
			var due: bool = not witness.drapeaux.get("recit.%s" % trigger.recit, false) \
				and StoryScene.holds(str(trigger.get("si", "")), witness.drapeaux)
			assert_false(due, "%s : %s jouerait à l'arrivée" % [Witnesses.label_of(witness), trigger.recit])


func test_the_place_name_is_only_kept_for_arrival_scenes() -> void:
	assert_true(Witnesses.is_arrival({"scene": "ch1_02_foyer", "lieu": "refuge_maitres"}))
	assert_false(Witnesses.is_arrival({"scene": "ch2_07_alerte", "lieu": "ecole_monts"}), "on parle à Sékou")


func test_chapters_one_and_two_key_scenes_have_a_witness() -> void:
	var scenes := Witnesses.load_all().map(func(w: Dictionary) -> String: return str(w.scene))
	for id: String in ["ch1_01_porte", "ch1_02_foyer", "ch1_03_lance", "ch1_04_aveu", "ch1_05_cercle",
			"ch1_06_leopard", "ch1_07_saut", "ch2_02_maitrise", "ch2_03_duel", "ch2_04_forge",
			"ch2_08_tchami", "ch2_09_depart"]:
		assert_true(scenes.has(id), "%s a un témoin" % id)
