extends GutTest
## Le chapitre 6 (dossier 06, les Lacs de Brume), lot 1 : ses sept lieux se chargent sous le
## climat des Lacs, sont habillés, ont un tracé valide (une principale et des détours qui
## paient), des paliers de combat plats et dégagés, et tiennent le budget de chaque niveau.

const PLACES: Array[String] = ["chenal_roseaux", "mbanda", "rizieres_terrasses", "ilot_pecheurs",
	"puits_eteints", "grand_puits", "colonne_puits"]
## Paliers où les combats du chapitre se poseront (lot 3) [D].
const FIGHT_CLEARINGS: Dictionary = {
	"chenal_roseaux": ["anguilles", "sanglier"],
	"rizieres_terrasses": ["terrasse_1", "terrasse_2", "replat_coumba"],
	"ilot_pecheurs": ["hameau", "pointe_archers"],
	"puits_eteints": ["gue_anguilles", "eau_immobile", "trou_du_silure"],
	"grand_puits": ["poste_torches", "palissade", "enclos_otages"],
	"colonne_puits": ["palier_1", "palier_2", "palier_3", "sommet"],
}


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_places_are_in_the_mist_lakes() -> void:
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "lacs_de_brume", id)
		place.free()


func test_places_are_on_the_map() -> void:
	var map := DataFile.load_dict("res://data/monde/carte.json")
	for id in PLACES:
		assert_eq(str(map.lieux.get(id, "")), "lacs_de_brume", id)


func test_every_place_is_dressed() -> void:
	for id in PLACES:
		var place := await _place(id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		assert_eq(place.get_node("Salle/Batisses").get_child_count(), data.get("batisses", []).size(),
			"%s : une bâtisse par ligne" % id)
		place.free()


## Une route qui récompense : une seule principale, au moins un détour qui finit sur une trouvaille.
func test_every_route_is_traced_and_pays() -> void:
	for id in PLACES:
		var layout := RoomLayout.load_place(id)
		assert_not_null(layout.trail, id)
		assert_eq(layout.validate(), [] as Array[String], id)
		assert_eq(Finds.validate(layout.data), [] as Array[String], id)
		var roles := []
		for v in layout.trail.voies:
			roles.append(v.role)
		assert_eq(roles.count("principale"), 1, "%s : une principale" % id)
		assert_true(roles.has("cul_de_sac") or roles.has("belvedere"), "%s : un détour" % id)
		assert_false(layout.data.get("trouvailles", []).is_empty(), "%s : une trouvaille" % id)


func test_fight_clearings_are_flat_and_clear() -> void:
	for id: String in FIGHT_CLEARINGS:
		var layout := RoomLayout.load_place(id)
		var centres := {}
		for c: Dictionary in layout.data.trace.clairieres:
			centres[c.id] = PlaceChecks.xz(c.centre)
		var place := await _place(id)
		var shapes := PlaceChecks.solid_shapes(place)
		for clearing: String in FIGHT_CLEARINGS[id]:
			assert_true(centres.has(clearing), "%s : palier %s" % [id, clearing])
			var centre: Vector2 = centres.get(clearing, Vector2.ZERO)
			assert_true(layout.trail.flat(centre, 4.0), "%s, %s : en pente" % [id, clearing])
			for slot in PlaceChecks.BATTLE_SLOTS:
				var at := centre + slot
				assert_true(layout.trail.walkable(at, 0.3), "%s, %s : place %s hors du tracé" % [id, clearing, at])
				for shape in shapes:
					assert_false(PlaceChecks.overlaps(shape, at, PlaceChecks.FIGHTER_RADIUS),
						"%s, %s : %s sur la place %s" % [id, clearing, shape.get_parent().name, at])
		place.free()


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		var state := GameState.new()
		state.place = id
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_process_frames(3)  # Distribution et météo : attendre leur attache différée avant mesure.
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			await wait_process_frames(2)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
		place.free()
		await wait_process_frames(2)


func test_owona_has_one_body_during_each_version_of_his_lake_battle() -> void:
	var state := Boot.debug_state("chapitre6_region")
	state.flags["ch6.etape"] = "colonne"
	state.position = Vector3(-82, 0, -96)
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(4)
	var cast := place.story.cast
	var field := place.get_node("Rencontres") as EncounterField
	for id in ["owona_brume", "owona_jour"]:
		assert_true(cast.shows("owona"), "Owona est là pour parler avant le combat")
		cast.suspend_for_battle(field.group(id))
		assert_false(cast.shows("owona"), id + " : pas de second Owona immobile dans l’arène")
		cast.restore_after_battle()
		assert_true(cast.shows("owona"), "son corps revient pour l’échange après le combat")
