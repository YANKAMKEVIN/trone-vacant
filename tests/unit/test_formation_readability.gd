extends GutTest


func test_preview_redirects_loss_without_consuming_randomness_or_health() -> void:
	var b := Battle.create(PracticeCatalog.make("formation"), "pratique", 17)
	b.start()
	var before := b.rng.state
	var preview := BattleMenu.new(b).preview(b.find("kame"), "frapper_lance", "pratique_tireur")
	assert_eq(preview.loss, 0.0)
	assert_eq(preview.receiver, "pratique_gardien")
	assert_gt(float(preview.redirect_loss), 0.0)
	assert_eq(b.rng.state, before)
	assert_eq(b.find("pratique_gardien").hp_ratio(), 1.0)
	var area := BattleMenu.new(b).preview(b.find("kame"), "cercle_de_lance", "pratique_tireur")
	assert_false(area.has("receiver"))
	assert_gt(float(area.loss), 0.0)


func test_roles_and_preparation_use_the_encounter_catalog() -> void:
	var b := Battle.create(PracticeCatalog.make("formation"), "pratique", 17)
	b.start()
	var leader := b.find("pratique_meneur")
	var plate := EnemyPlate.new(leader, b.catalog)
	add_child_autofree(plate)
	preload("res://game/battle/tactical_readability.gd").refresh(b, leader, plate)
	assert_false(plate._name.text.is_empty())
	assert_false(plate._intent.text.is_empty())
	b.current = leader
	b.perform(BattleAction.make("technique", leader.uid, "pratique_rallier", []))
	plate.refresh(leader, [], false)
	preload("res://game/battle/tactical_readability.gd").refresh(b, leader, plate)
	assert_true("3/3" in plate._intent.text)
	var chip := plate._effects.get_child(plate._effects.get_child_count() - 1)
	assert_eq(chip.get_child(0).text, b.catalog.effect("pratique_preparation").nom)
	assert_false("pratique_preparation" in chip.get_child(0).text)
	plate.refresh(leader, [], false)
	assert_eq(plate._effects.get_child_count(), leader.effects.size(),
		"les anciennes pastilles ne participent plus au calcul de largeur")


func test_formation_shooter_has_a_dedicated_visible_position() -> void:
	var b := Battle.create(PracticeCatalog.make("formation"), "pratique", 17)
	var spots := BattleStage.layout(b)
	assert_eq(spots.pratique_tireur, Vector3(4.0, 0, -4.0))
	assert_gt(spots.pratique_tireur.distance_to(spots.pratique_meneur), 1.5)
	var legacy := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	assert_eq(BattleStage.layout(legacy).size(), legacy.fighters.size())


func test_long_interception_hint_does_not_widen_the_plate_content() -> void:
	var b := Battle.create(PracticeCatalog.make("formation"), "pratique", 17)
	var plate := EnemyPlate.new(b.find("pratique_tireur"), b.catalog)
	add_child_autofree(plate)
	plate.show_preview(0.0, "INTERCEPTED BY A VERY LONG GUARDIAN NAME")
	await get_tree().process_frame
	assert_lte(plate.get_child(0).size.x, plate.size.x)
	assert_true(plate.clip_contents)


func test_bile_is_separated_from_the_colossus_only_in_3d() -> void:
	var b := Battle.create(BattleCatalog.shared(), "ch7_colosse", 17)
	var three := BattleStage.layout(b)
	var two := BattleStage.layout(b, true)
	assert_gt(three.bile.distance_to(three.colosse_fer), 3.5)
	assert_eq(two.bile, Vector3(3.7, 0, -0.15), "le placement peint garde sa disposition")
	assert_eq(three.colosse_fer, two.colosse_fer)
