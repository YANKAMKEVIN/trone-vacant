extends GutTest
## Crêtes, Sentier et Forêt des brumes posés dans le jeu : nuages en relief, arête sans plateau, pins tenus debout,
## matières partagées par le bord, budget des trois niveaux à tous les moments montrés.

const PLACES := {"cretes": "jour", "sentier_brumes": "nuit", "foret_brumes": "nuit"}


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(id: String, moment: String) -> Place:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	state.flags = {"prologue.fini": true, "chapitre1.fini": true}
	state.position = RoomLayout.load_place(id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_process_frames(2)
	return place


func test_clouds_peaks_and_ridge_are_in_place() -> void:
	for id: String in PLACES:
		var place := await _place(id, PLACES[id])
		assert_true(place.far.sea.material_override is ShaderMaterial, "%s : bancs de nuages" % id)
		var ground := place.get_node("Salle/Sol/Terrain") as MeshInstance3D
		var edge := place.far.get_node("Bord") as MeshInstance3D
		assert_same(edge.mesh.surface_get_material(0), ground.material_override, "%s : bord et sol d'une seule matière" % id)
		assert_eq(place.far.landmarks.find_children("Calotte*", "", true, false).size(), 0, "%s : plus de cône" % id)
		assert_not_null(place.far.landmarks.get_node_or_null("Pic"), id)
		place.free()


func test_ridge_drops_into_the_clouds_on_both_sides() -> void:
	var layout := RoomLayout.load_place("cretes")
	var sea := FarLayout.cloud_sea_y(FarLayout.for_place(layout.data))
	for x: float in [-38.0, 38.0]:
		assert_lt(layout.ground_y(x, 0.0), sea, "le sol plonge sous les nuages en x = %s" % x)
	for clearing in layout.trail.clairieres:
		assert_almost_eq(layout.ground_y(clearing.centre.x, clearing.centre.y), float(clearing.y), 0.01, "palier %s" % clearing.id)


func test_pines_of_the_ridge_stand_beside_the_way() -> void:
	var layout := RoomLayout.load_place("cretes")
	for prop: Dictionary in layout.data.props:
		if str(prop.id).begins_with("pin"):
			var at := Vector2(prop.position[0], prop.position[2])
			assert_between(layout.field().sample(layout.field().f, at), 0.2, 1.4, "%s au bord, ni dessus ni dans le vide" % prop.id)


func test_school_has_two_torches_at_night_only() -> void:
	for moment: String in ["nuit", "jour"]:
		var place := await _place("sentier_brumes", moment)
		var lamps := place.far.landmarks.find_children("Foyer", "OmniLight3D", true, false)
		assert_eq(lamps.size(), 1 if moment == "nuit" else 0, moment)
		place.free()


func test_mist_follows_the_fog_of_the_moment() -> void:
	var seen := {}
	for moment: String in ["nuit", "jour"]:
		var place := await _place("foret_brumes", moment)
		var mist := place.get_node("Salle/Dehors/Brumes") as MultiMeshInstance3D
		seen[moment] = ((mist.material_override as ShaderMaterial).get_shader_parameter("couleur") as Color).get_luminance()
		place.free()
	assert_gt(float(seen.jour), float(seen.nuit) + 0.2)


func test_every_tier_budget_holds_at_every_moment() -> void:
	var budget := PerfBudget.load_default()
	for id: String in PLACES:
		for moment: String in ["jour", "soir", "nuit"]:
			var place := await _place(id, moment)
			for tier in Graphics.tiers.order:
				Graphics.apply(tier)
				Graphics.apply_to_scene(place)
				var stats := SceneStats.collect(place)
				gut.p("%s %s %s %s" % [id, moment, tier, stats])
				assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s, %s : %s" % [id, moment, tier, stats])
			place.free()
