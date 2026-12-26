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

func _ground(x: float, z: float) -> float:
	var region := _json("res://data/regions/lacs_region.json")
	var heights := Marshalls.base64_to_raw(str(region.hauteurs))
	return heights.decode_s16((int(round(z + 150.0)) * int(region.cote) + int(round(x + 150.0))) * 2) / 100.0

func test_owona_kneels_then_falls_back_into_the_lake() -> void:
	var steps: Array = _json("res://data/recit/scenes/ch6_11_owona.json").etapes
	var order: Array[String] = []
	for step: Dictionary in steps:
		if step.get("evenement", "") == "jeu_scene": order.append(str(step.id))
		elif step.has("choix"): order.append("choix")
	assert_eq(order, ["owona_genoux", "owona_bascule", "choix", "owona_repeche"] as Array[String])
	var takes: Dictionary = _json("res://data/recit/interpretation_3d.json").scenes
	var kneel: Array = takes.owona_genoux.acteurs.owona
	assert_eq(str(kneel[kneel.size() - 1].pose), "genou_leve")
	assert_true(bool(takes.owona_genoux.pieds_au_sol.owona), "le genou touche le sol, il ne flotte pas")
	var fall: Array = takes.owona_bascule.acteurs.owona
	var from: Array = fall[0].position
	var to: Array = fall[fall.size() - 1].position
	assert_gt(_ground(from[0], from[1]), 12.5, "il part du plateau")
	assert_lt(_ground(to[0], to[1]), -0.3, "il finit dans l'eau du lac, qui est à zéro")
	assert_true(takes.owona_bascule.inserts.has("lac"), "la réplique de la chute regarde l'eau")
	# « C'était toi » se dit à genoux, les deux genoux au sol, la caméra à sa hauteur.
	var knees: Dictionary = takes.owona_genoux.poses.genou_leve
	assert_gt(float(knees.LeftLeg[0]), 100.0, "jambe gauche repliée")
	assert_gt(float(knees.RightLeg[0]), 100.0, "jambe droite repliée")
	var face: Dictionary = takes.owona_genoux.inserts.owona
	assert_lt(float(face.de[1]) - float(face.point[1]), 0.2, "la caméra est à hauteur de son visage, pas au-dessus")
	# La chute part des genoux et l'eau répond.
	assert_eq(str(fall[2].pose), "bascule_g", "il bascule depuis les genoux, sans se relever")
	var splash: Dictionary = takes.owona_bascule.objets.gerbe[0]
	assert_eq(str(splash.type), "gerbe")
	assert_almost_eq(float(splash.point[0]), float(fall[fall.size() - 1].position[0]), 0.6, "la gerbe jaillit où il tombe")
	# Il tient le bord, dos au lac : derrière lui, le sol tombe.
	var sika: Array = takes.owona_genoux.heros.sika[1].position
	var away := Vector2(from[0] - sika[0], from[1] - sika[1]).normalized()
	assert_lt(_ground(from[0] + away.x * 10.0, from[1] + away.y * 10.0), 11.0)
	var rescued: Array = takes.owona_repeche.acteurs.owona
	assert_between(_ground(rescued[0].position[0], rescued[0].position[1]), 0.1, 1.5, "repêché sur la berge")

func test_the_chapter_opens_in_a_pirogue_on_the_water() -> void:
	var steps: Array = _json("res://data/recit/scenes/ch6_01_reve.json").etapes
	var order: Array[String] = []
	for step: Dictionary in steps:
		if step.has("evenement") and str(step.evenement) != "rejoint": order.append(str(step.get("id", step.evenement)))
	assert_eq(order, ["chenal_pose", "reve", "carton", "chenal_pirogue", "chenal_rive"] as Array[String])
	var takes: Dictionary = _json("res://data/recit/interpretation_3d.json").scenes
	var boat := {}
	for piece: Dictionary in _json("res://data/lieux/lacs_region.json").batisses:
		if str(piece.id) == "pirogue_15": boat = piece
	assert_eq(str(boat.get("type", "")), "pirogue_roseaux")
	var hull := Vector2(boat.position[0], boat.position[2])
	for take: String in ["chenal_pose", "chenal_pirogue"]:
		var sika: Array = takes[take].heros.sika[0].position
		var ndeye: Array = takes[take].acteurs.ndeye_pirogue[0].position
		for seat: Array in [sika, ndeye]:
			assert_lt(Vector2(seat[0], seat[1]).distance_to(hull), 2.0, "à bord")
			assert_lt(_ground(seat[0], seat[1]), 0.0, "sur l'eau")
	var landed: Array = takes.chenal_rive.heros.sika
	assert_gt(_ground(landed[landed.size() - 1].position[0], landed[landed.size() - 1].position[1]), 0.0, "Sika reprend la main sur la rive")
	var stern := {}
	for member: Dictionary in _json("res://data/recit/declencheurs/lacs_region.json").acteurs:
		if str(member.id) == "ndeye_pirogue": stern = member
	assert_eq(str(stern.get("pendant", "")), "ch6_01_reve", "ensuite Ndèye suit Sika")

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
