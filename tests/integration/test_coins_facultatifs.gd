extends GutTest
## Combats de terrain et coins facultatifs des chapitres 3, 5 et 11 [D] (11 décembre) : chaque
## combat garde un coin sur une fausse route ou un belvédère, sur un terrain plat dont les places
## sont praticables, ne vit que pendant son étape, et ne voit pas le chemin de l'histoire (sauf le
## champ de la lance, sur la route de la lance brisée). Les trouvailles neuves se prennent, et
## les bots des trois chapitres livrent chacun de ces combats.

const FIGHTS := {
	"chemin_pelerins": {"source_chiens": "ch3.etape=", "belvedere_singes": "ch3.etape="},
	"col_des_vents": {"abri_hyenes": "ch5.etape=col"},
	"falaises_vent": {"champ_lance": "ch5.etape=falaises"},
	"rive_est": {"grenier_chacals": "ch11.etape=rive_est"},
	"rive_ouest": {"abri_chacals": "ch11.etape=rive_ouest"},
}
const FINDS := {"chemin_pelerins": "source_cachee", "falaises_vent": "pointe_lance", "gue_deux_rives": "banc_est"}
const BOTS := {"chapitre3": ["source_chiens", "belvedere_singes"], "chapitre5_justice": ["abri_hyenes", "champ_lance"],
	"chapitre5_pardon": ["champ_lance"], "chapitre11": ["grenier_chacals", "abri_chacals"]}
## Places des combattants autour du centre d'un terrain (comme test_traces).
const SLOTS: Array[Vector2] = [Vector2(-2.1, 1.2), Vector2(-3.0, -0.2), Vector2(-3.9, -1.6),
	Vector2(2.1, 1.4), Vector2(3.0, 0.0), Vector2(3.9, -1.4), Vector2(3.7, -0.4), Vector2(4.6, -1.8)]
## Le guet porte à 6 m : au-delà de 8 m du chemin de l'histoire, un garde ne l'arrête pas.
const AWAY: float = 8.0


func _placement(place: String, id: String) -> Dictionary:
	for e: Dictionary in DataFile.load_dict("res://data/battle/placements/%s.json" % place).rencontres:
		if e.id == id:
			return e
	return {}


func test_each_fight_stands_on_a_flat_clearing_in_its_step() -> void:
	var encounters := BattleCatalog.shared().encounters
	for place: String in FIGHTS:
		var layout := RoomLayout.load_place(place)
		assert_eq(layout.trail.validate(Vector2(layout.data.size.width, layout.data.size.depth)), [] as Array[String], place)
		for id: String in FIGHTS[place]:
			var e := _placement(place, id)
			assert_false(e.is_empty(), "%s : %s" % [place, id])
			assert_true(encounters.has(str(e.get("rencontre", ""))), id)
			assert_string_contains(str(e.get("si", "")), FIGHTS[place][id])
			var centre := Vector2(e.terrain.centre[0], e.terrain.centre[1])
			var yaw := deg_to_rad(float(e.terrain.yaw_deg))
			assert_true(layout.trail.flat(centre, 4.0), "%s : terrain en pente" % id)
			for slot in SLOTS:
				assert_true(layout.trail.walkable(centre + slot.rotated(-yaw), 0.3), "%s : place %s" % [id, slot])


func test_no_rock_or_hut_stands_on_a_fighter() -> void:
	for place: String in FIGHTS:
		var slots := PlaceChecks.battle_slots(place).filter(func(s: Dictionary) -> bool: return s.rencontre in FIGHTS[place])
		var state := GameState.new()
		state.place = place
		state.position = RoomLayout.load_place(place).spawn
		var node := Place.create(state)
		add_child_autofree(node)
		await wait_physics_frames(3)
		for shape in PlaceChecks.solid_shapes(node):
			for slot: Dictionary in slots:
				assert_false(PlaceChecks.overlaps(shape, slot.point, PlaceChecks.FIGHTER_RADIUS),
					"%s, %s : %s sur la place %s" % [place, slot.rencontre, shape.get_parent().name, slot.point])
		assert_gt(slots.size(), 0, place)


func test_the_guards_do_not_watch_the_story_road() -> void:
	for place: String in FIGHTS:
		for id: String in FIGHTS[place]:
			if id == "champ_lance":
				continue
			var e := _placement(place, id)
			var guard := Vector2(e.terrain.centre[0], e.terrain.centre[1]) \
				+ Vector2(3.0, 0.0).rotated(-deg_to_rad(float(e.terrain.yaw_deg)))
			var layout := RoomLayout.load_place(place)
			var road: Dictionary = layout.trail.voies.filter(func(v: Dictionary) -> bool: return v.role == "principale")[0]
			for p: Vector3 in road.samples:
				assert_gt(Vector2(p.x, p.z).distance_to(guard), AWAY, "%s : %s voit la route" % [place, id])


func test_the_new_finds_can_be_taken() -> void:
	for place: String in FINDS:
		var layout := RoomLayout.load_place(place)
		assert_eq(Finds.validate(layout.data), [] as Array[String], place)
		var found := false
		for find: Dictionary in layout.data.trouvailles:
			if find.id == FINDS[place]:
				found = true
				assert_true(layout.trail.walkable(Vector2(find.position[0], find.position[1]), 0.2), place)
		assert_true(found, place)


func test_the_bots_fight_every_optional_group() -> void:
	for bot: String in BOTS:
		var journey := BotJourney.load_journey(bot)
		for id: String in BOTS[bot]:
			assert_has(journey.expect_flags, "combat." + id, bot)
