extends GutTest
## Le cristal existe dans le relief ; sa collecte et la réparation locale ont des effets visibles.
var _names: Dictionary


func before_each() -> void:
	_names = HeroNames.flags


func after_each() -> void:
	HeroNames.flags = _names


func _place(quest: String) -> Place:
	var state := Boot.debug_state("chapitre5_conseil")
	state.flags["recit.ch5_07_conseil"] = true
	state.flags["quete.puits"] = quest
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = false
	add_child_autofree(place)
	await wait_process_frames(5)
	return place


func test_the_crystal_is_reachable_and_disappears_when_collected() -> void:
	var place := await _place("en_cours")
	var body := place.get_node("Salle/Objets/cristal_puits") as Node3D
	var crystal := body.get_child(0) as CliffCrystal
	assert_not_null(crystal)
	assert_true(crystal.visible)
	var at := Vector2(body.position.x, body.position.z)
	assert_lt(at.distance_to(Vector2(-118.6, -39.0)), 0.6, "près du déclencheur réel")
	assert_almost_eq(body.position.y, place.layout.ground_y(at.x, at.y), 0.01, "posé sur le relief")
	assert_between((body.get_meta("size") as Vector3).y, 0.30, 0.50, "un cristal transportable")
	var line: Dictionary = StoryCatalog.shared().scene("ch5_q_cristal").steps[0]
	assert_eq(str(line.get("objet", "")), "cristal_puits")
	place.state.flags["quete.puits"] = "cristal"
	await wait_process_frames(12)
	assert_false(crystal.visible, "on ne laisse pas un double après le prélèvement")


func test_repairing_the_well_does_not_restore_the_other_machines() -> void:
	var place := await _place("cristal")
	var energy := place.get_node("Energie") as RegionEnergy
	var well := place.get_node("Salle/Batisses/puits/Vent") as WindMotion
	var water := place.get_node("Salle/Batisses/puits/Piece/EauRetrouvee") as WellFlow
	energy._settle()
	water._process(0.5)
	assert_false(water.visible, "aucune eau soulevée avant la réparation")
	var province_before := KitWind.energy
	assert_almost_eq(well.local_energy, 0.0, 0.001)
	place.state.flags["quete.puits"] = "finie"
	energy._settle()
	water._process(0.5)
	assert_true(water.visible, "l'eau rend la remise en marche immédiatement lisible")
	assert_almost_eq(well.local_energy, 0.85, 0.001)
	assert_almost_eq(KitWind.energy, province_before, 0.001, "le Tribut n'est pas résolu par cette quête")
	assert_false(place.state.flags.get("region.savanes.rallume", false))
	var reduced := Settings.values.switch("mouvements_reduits")
	Settings.values.set_switch("mouvements_reduits", true)
	water._process(0.5)
	var still := water.drops.get_instance_transform(4)
	water._process(0.5)
	assert_eq(water.drops.get_instance_transform(4), still, "eau présente mais fixe en mouvements réduits")
	Settings.values.set_switch("mouvements_reduits", reduced)


func test_the_repair_keeps_the_same_view_before_and_after_the_water_returns() -> void:
	var place := await _place("cristal")
	var director := place.story
	assert_true(director.play("ch5_q_puits_2"))
	var before: Dictionary = director.staging.shot.duplicate()
	assert_eq(str(before.get("objet", "")), "puits")
	director.panel.tap()
	director.panel.tap()
	director._process(0.8)
	assert_eq(str(director.runner.current().get("dit", "")), "femme_puits")
	assert_eq(director.staging.shot.oeil, before.oeil, "aucun changement de côté qui masque la comparaison")
	assert_eq(director.staging.shot.vise, before.vise)
	assert_eq(director.staging.shot.qui, "femme_puits", "le nouveau locuteur reste identifié")
