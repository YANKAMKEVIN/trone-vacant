extends GutTest
## Les bassins où l'on nage dans les lieux tracés (`trace.nages`, exploration lot 7) : chacun
## touche le chemin en un seul endroit (pas de raccourci à la nage autour d'un passage gardé),
## reste dans le lieu, sur une eau profonde, sans objet dedans ([SwimCheck]).

const FLEUVE: Array[String] = ["gue_hippopotames", "ile_paletuviers", "iles_basses", "itondo",
	"mangrove", "peage_pointe", "vannes"]


func _rules(layout: RoomLayout) -> SwimRules:
	var rules := SwimRules.load_default()
	rules.set_zones(layout.data.get("zones", []), layout.ground_y)
	return rules


func test_every_pool_is_sound() -> void:
	var checked := 0
	for file in DirAccess.get_files_at("res://data/lieux"):
		if not file.ends_with(".json"):
			continue
		var layout := RoomLayout.load_place(file.get_basename())
		if layout.trail == null or layout.trail.nages.is_empty():
			continue
		checked += 1
		var problems := SwimCheck.problems(layout, _rules(layout))
		assert_eq(problems, [] as Array[String], "%s : %s" % [file, problems])
	assert_gt(checked, 7, "les lieux du Grand Fleuve et le banc ont des bassins")


func test_the_great_river_places_have_pools() -> void:
	for id in FLEUVE:
		var layout := RoomLayout.load_place(id)
		assert_false(layout.trail.nages.is_empty(), "%s : au moins un bassin" % id)
		for w in layout.trail.nages:
			assert_true(layout.field().swim_open(w.centre), "%s : %s ouvert" % [id, w.id])


## Bug du 11 décembre : l'eau de la mangrove et du péage était posée sous le sol (dalle calée sur
## le relief sous son centre, hors du chemin) ; elle est maintenant au-dessus du fond.
func test_water_is_drawn_above_the_ground() -> void:
	for id in FLEUVE:
		var layout := RoomLayout.load_place(id)
		var rules := _rules(layout)
		for w in layout.trail.nages:
			var surface := rules.surface_at(w.centre)
			assert_gt(surface, layout.ground_y(w.centre.x, w.centre.y), "%s : eau au-dessus du fond" % id)


func test_a_pool_against_two_stretches_is_refused() -> void:
	var layout := RoomLayout.load_place("gue_hippopotames")
	# Entre le gué et le rocher : la grande voie et sa fourche passent toutes deux à côté.
	var rules := _rules(layout)
	var far := SwimCheck.disc_problems(layout, rules, Vector2(30, 0), 5.0, "dehors")
	assert_false(far.is_empty(), "un bassin hors du lieu est refusé")
	var cross := SwimCheck.disc_problems(layout, rules, Vector2(0.5, 14.0), 6.0, "fourche")
	assert_false(cross.is_empty(), "un bassin entre deux voies est refusé : %s" % [cross])
