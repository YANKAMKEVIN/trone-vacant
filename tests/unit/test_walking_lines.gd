extends GutTest
## Rencontres de route et répliques en marchant (voie C, lot C4).

const ROADS: Array[String] = ["sentier_brumes", "foret_brumes", "passe_basse"]


func _line(id: String, at: Array, si := "") -> Dictionary:
	return {"id": id, "position": at, "rayon": 3.0, "dit": "kame", "texte": "Une phrase.", "si": si}


func test_next_line_needs_the_spot_the_condition_and_a_first_time() -> void:
	var lines: Array[Dictionary] = [_line("a", [0, 0], "ch2.etape=retour"), _line("b", [10, 0])]
	assert_true(WalkingLines.next_line(lines, Vector2(20, 0), {}).is_empty(), "loin de tout : rien")
	assert_true(WalkingLines.next_line(lines, Vector2(1, 0), {}).is_empty(), "condition non tenue")
	assert_eq(WalkingLines.next_line(lines, Vector2(1, 0), {"ch2.etape": "retour"}).id, "a")
	assert_eq(WalkingLines.next_line(lines, Vector2(9, 1), {}).id, "b")
	var said := {WalkingLines.said_flag("b"): true}
	assert_true(WalkingLines.next_line(lines, Vector2(9, 1), said).is_empty(), "une seule fois")


func test_duration_grows_with_the_line() -> void:
	assert_eq(WalkingLines.duration({"texte": "Court."}), WalkingLines.BASE_DURATION)
	assert_gt(WalkingLines.duration({"texte": "x".repeat(120)}), WalkingLines.BASE_DURATION + 3.0)
	assert_eq(WalkingLines.duration({"texte": "x", "duree": 2.0}), 2.0)


## Critère du lot : chaque route du chapitre 1 et 2 a au moins deux moments où s'arrêter, et des
## répliques en marchant ; tout est posé dans le lieu et renvoie à une scène qui existe.
func test_every_road_has_two_moments_and_lines() -> void:
	var catalog := StoryCatalog.shared()
	for road in ROADS:
		var moments := StoryCatalog.triggers(road).filter(func(t: Dictionary) -> bool:
			return String(t.get("recit", "")).begins_with("route_"))
		assert_gte(moments.size(), 2, "%s : deux moments de route" % road)
		for t: Dictionary in moments:
			assert_true(catalog.has_scene(String(t.recit)), String(t.recit))
			assert_true(_inside(road, t.position), "%s : %s dans le lieu" % [road, t.id])
		var lines := WalkingLines.for_place(road)
		assert_gte(lines.size(), 2, "%s : répliques en marchant" % road)


func test_lines_are_placed_named_and_unique() -> void:
	var ids := {}
	for road in ROADS + ["cretes"]:
		for line in WalkingLines.for_place(road):
			assert_false(ids.has(line.id), "id unique : %s" % line.id)
			ids[line.id] = true
			assert_true(_inside(road, line.position), "%s : %s dans le lieu" % [road, line.id])
			assert_true(StoryCatalog.shared().characters.has(String(line.dit)), "personnage connu : %s" % line.dit)
			assert_lt(String(line.texte).length(), 110, "réplique courte : %s" % line.id)


## Un personnage de route a son modèle peint (règle 10 : pas de volume neutre devant Kevin).
func test_road_characters_have_a_painted_model() -> void:
	var models := DataFile.load_dict("res://data/personnages/modeles.json")
	for road in ROADS:
		for actor in StoryCatalog.actors(road):
			if String(actor.get("id", "")).ends_with("_route") or String(actor.get("id", "")) == "berger_abri":
				assert_true(models.has(String(actor.personnage)), String(actor.personnage))


func _inside(place: String, at: Array) -> bool:
	var size: Dictionary = RoomLayout.load_place(place).data.size
	return absf(float(at[0])) < float(size.width) * 0.5 and absf(float(at[1])) < float(size.depth) * 0.5
