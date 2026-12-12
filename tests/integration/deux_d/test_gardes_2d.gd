extends GutTest
## Les ennemis visibles du jeu 2D ([GuardPosts2D]) : un groupe posté monte la garde avec le guet
## du 3D ([EncounterWatch]) ; arriver dans son dos donne l'avantage, être vu donne le combat
## (embuscade si Kamé lui tourne le dos) ; une victoire retire le poste, une fuite lui laisse un
## répit. Essai sur la carte des jardins, avec un groupe posté pour le test.

const ENTRY: Dictionary = {"id": "essai", "rencontre": "prologue_jardins", "regard_deg": 0.0,
	"terrain": {"centre": [0.0, 0.0]}}
const GUET: Dictionary = {"portee": 5.0, "demi_angle_deg": 35.0, "balayage_deg": 0.0,
	"contact": 1.4, "dos_deg": 110.0, "repit": 4.0}


func _place() -> Place2D:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.flags = {"eclairage": "nuit"}
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _posts(place: Place2D) -> GuardPosts2D:
	var field := place.get_node("Rencontres") as EncounterField2D
	field.posts.settings = GUET
	return field.posts


## Kamé à [param at] (m), tourné vers [param yaw].
func _put(place: Place2D, at: Vector2, yaw: float) -> void:
	place.hero.position = place.layout.to_px(at)
	place.hero.set_facing(yaw)


func test_posted_group_stands_painted_with_its_gaze() -> void:
	var place := await _place()
	var posts := _posts(place)
	var g := posts.post(ENTRY)
	assert_gt((g["figures"] as Array).size(), 0, "les ennemis sont sur la carte")
	for body: Figure2D in g["figures"]:
		assert_eq(body.get_parent(), place.world, "dans le monde trié en profondeur")
		assert_eq(body.facing, "haut", "regard 0° : vers le haut de l'écran")
	assert_gt((g["cone"] as Polygon2D).polygon.size(), 3, "éventail du regard tracé")
	assert_eq(posts.get_parent(), place, "postes dans l'espace du lieu")


func test_reaching_the_back_unseen_gives_advantage() -> void:
	var place := await _place()
	var posts := _posts(place)
	var g := posts.post(ENTRY)
	var watch: EncounterWatch = g["watch"]
	var got := [""]
	posts.spotted.connect(func(_id: String, o: String) -> void: got[0] = o)
	_put(place, watch.position + Vector2(0.0, 1.0), 0.0)
	assert_true(posts.step(0.016))
	assert_eq(got[0], "avantage")


func test_seen_from_the_front_starts_the_fight() -> void:
	var place := await _place()
	var posts := _posts(place)
	var watch: EncounterWatch = posts.post(ENTRY)["watch"]
	var got := [""]
	posts.spotted.connect(func(_id: String, o: String) -> void: got[0] = o)
	# Devant le guetteur (vers −z), face à lui (regard vers +z, yaw π).
	_put(place, watch.position + Vector2(0.0, -3.0), PI)
	posts.step(0.016)
	assert_eq(got[0], "normal")


func test_seen_while_turning_the_back_is_an_ambush() -> void:
	var place := await _place()
	var posts := _posts(place)
	var watch: EncounterWatch = posts.post(ENTRY)["watch"]
	var got := [""]
	posts.spotted.connect(func(_id: String, o: String) -> void: got[0] = o)
	_put(place, watch.position + Vector2(0.0, -3.0), 0.0)
	posts.step(0.016)
	assert_eq(got[0], "embuscade")


func test_far_away_nothing_happens() -> void:
	var place := await _place()
	var posts := _posts(place)
	var watch: EncounterWatch = posts.post(ENTRY)["watch"]
	_put(place, watch.position + Vector2(0.0, 9.0), 0.0)
	assert_false(posts.step(0.016))


func test_after_a_flight_the_group_rests() -> void:
	var place := await _place()
	var posts := _posts(place)
	var watch: EncounterWatch = posts.post(ENTRY)["watch"]
	posts.rest("essai")
	_put(place, watch.position + Vector2(0.0, -3.0), PI)
	assert_false(posts.step(1.0), "répit : il ne voit pas Kamé")
	posts.step(3.5)
	assert_true(posts.step(0.016), "le répit passé, il le voit")


func test_beaten_group_leaves_the_map() -> void:
	var place := await _place()
	var posts := _posts(place)
	var g := posts.post(ENTRY)
	var body: Figure2D = (g["figures"] as Array)[0]
	posts.remove("essai")
	assert_true(posts.find("essai").is_empty())
	assert_true(body.is_queued_for_deletion())


func test_spotted_group_engages_the_fight() -> void:
	var place := await _place()
	var field := place.get_node("Rencontres") as EncounterField2D
	field.autoplay = true
	field._entries.append(ENTRY)
	var posts := _posts(place)
	var watch: EncounterWatch = posts.post(ENTRY)["watch"]
	var opening := [""]
	field.engaged.connect(func(_id: String, o: String) -> void: opening[0] = o)
	_put(place, watch.position + Vector2(0.0, 1.0), 0.0)
	posts.step(0.016)
	assert_true(field.busy, "le combat part")
	assert_eq(opening[0], "avantage")
	assert_false(posts.visible, "les postes s'effacent pendant le combat")


func test_map_can_move_a_post_onto_its_painting() -> void:
	var place := await _place()
	place.layout.data["postes"] = {"essai": [700, 900]}
	var g := _posts(place).post(ENTRY)
	var middle := place.layout.to_px((g["watch"] as EncounterWatch).position)
	assert_lt(middle.distance_to(Vector2(700, 900)), 1.0, "le milieu du groupe au point de la carte")
