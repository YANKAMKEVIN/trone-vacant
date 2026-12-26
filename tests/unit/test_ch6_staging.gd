extends GutTest
## Chapitre 6 : Ndèye marche avec Sika aux Lacs sans être dans l'équipe ; la chute d'Owona et les
## retrouvailles de Nanga et d'Ébéné sont jouées par les corps, plus seulement racontées.

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _state(flags: Dictionary) -> GameState:
	var state := GameState.new()
	state.place = "lacs_region"
	state.party = HeroSwitch.start_party("sika")
	state.flags = flags
	return state

func test_ndeye_travels_with_sika_until_the_chapter_ends() -> void:
	var none: Array[String] = []
	assert_eq(PartyFollowers.with_guests(_state({}), none.duplicate()), ["ndeye"] as Array[String])
	assert_eq(PartyFollowers.with_guests(_state({"chapitre6.fini": true}), none.duplicate()), none)
	var elsewhere := _state({})
	elsewhere.place = "savanes_region"
	assert_eq(PartyFollowers.with_guests(elsewhere, none.duplicate()), none)

func test_a_guest_never_exceeds_the_visible_bodies() -> void:
	var full: Array[String] = []
	for i in FollowTrail.load_default().max_followers: full.append("x%d" % i)
	assert_eq(PartyFollowers.with_guests(_state({}), full.duplicate()), full)

func test_owona_kneels_then_falls_back_before_the_choice() -> void:
	var steps: Array = _json("res://data/recit/scenes/ch6_11_owona.json").etapes
	var order: Array[String] = []
	for step: Dictionary in steps:
		if step.get("evenement", "") == "jeu_scene": order.append(str(step.id))
		elif step.has("choix"): order.append("choix")
	assert_eq(order, ["owona_genoux", "owona_bascule", "choix"] as Array[String])
	var takes: Dictionary = _json("res://data/recit/interpretation_3d.json").scenes
	var kneel: Array = takes.owona_genoux.acteurs.owona
	assert_eq(str(kneel[kneel.size() - 1].pose), "genou_leve")
	var fall: Array = takes.owona_bascule.acteurs.owona
	assert_eq(str(fall[fall.size() - 1].pose), "bascule")
	var from := Vector2(fall[0].position[0], fall[0].position[1])
	var to := Vector2(fall[fall.size() - 1].position[0], fall[fall.size() - 1].position[1])
	var sika: Array = takes.owona_bascule.heros.sika
	var hero := Vector2(sika[0].position[0], sika[0].position[1])
	assert_gt(to.distance_to(hero), from.distance_to(hero) + 1.0, "il bascule loin de Sika")

func test_nanga_holds_his_son_only_when_ebene_came_back() -> void:
	var steps: Array = _json("res://data/recit/scenes/ch6_12_serment.json").etapes
	assert_eq(str(steps[0].get("si", "")), "!ch6.ebene_deserte")
	assert_eq(str(steps[1].get("id", "")), "nanga_ebene")
	var take: Dictionary = _json("res://data/recit/interpretation_3d.json").scenes.nanga_ebene
	var father: Array = take.acteurs.nanga
	var son: Array = take.acteurs.ebene
	var a := Vector2(father[father.size() - 1].position[0], father[father.size() - 1].position[1])
	var b := Vector2(son[son.size() - 1].position[0], son[son.size() - 1].position[1])
	assert_between(a.distance_to(b), 0.45, 0.8, "à portée de bras")
	assert_eq(str(father[father.size() - 1].pose), "etreinte")
