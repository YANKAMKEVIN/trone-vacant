extends GutTest
## Chapitre 9 : Modou est à l'image quand il parle, Pa Eboa meurt sur une berge devant une pirogue
## à flot, et le festin d'Itôndo cadre ceux qui parlent.

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _takes() -> Dictionary:
	return _json("res://data/recit/interpretation_3d.json").scenes

func _steps(scene: String) -> Array:
	return _json("res://data/recit/scenes/%s.json" % scene).etapes

func _framed(scene: String, takes: Dictionary) -> int:
	var count := 0
	var current: Dictionary = {}
	for step: Dictionary in _steps(scene):
		if str(step.get("evenement", "")) == "jeu_scene":
			assert_true(takes.has(str(step.id)), scene + " : prise " + str(step.id))
			current = takes.get(str(step.id), {})
		if str(step.get("plan", "")) == "insert":
			assert_true(current.get("inserts", {}).has(str(step.objet)), scene + " : cadre " + str(step.objet))
			count += 1
	return count

func test_modou_has_a_body_in_both_scenes_and_yields_to_his_fighter() -> void:
	var cast := {}
	for actor: Dictionary in _json("res://data/recit/declencheurs/fleuve_region.json").acteurs:
		if str(actor.personnage) == "modou": cast[str(actor.get("pendant", ""))] = actor
	assert_true(cast.has("ch9_08_embuscade"))
	assert_true(cast.has("ch9_11_tour"))
	var fighters := _json("res://data/battle/combattants.json")
	for id: String in ["modou", "modou_embuscade"]:
		assert_eq(str(fighters[id].get("personnage_recit", "")), "modou", id + " : le corps de récit cède au double de combat")
	assert_eq(str(fighters.garde_modou.get("personnage_recit", "")), "garde_lance")
	var takes := _takes()
	assert_gt(_framed("ch9_08_embuscade", takes), 4)
	assert_gt(_framed("ch9_11_tour", takes), 3)
	assert_eq(str(takes.embuscade_lame.acteurs.modou[-1].pose), "lance_levee", "la lame est sur Kamé")
	assert_true(takes.embuscade_lame.objets.has("lance_modou"))

func test_pa_eboa_dies_on_the_bank_before_a_floating_pirogue() -> void:
	var takes := _takes()
	var boat: Dictionary = {}
	for piece: Dictionary in _json("res://data/lieux/fleuve_region.json").batisses:
		if str(piece.id) == "pirogue_13": boat = piece
	assert_eq(str(boat.get("type", "")), "pirogue")
	assert_almost_eq(float(boat.position[1]), 0.06, 0.001, "à fleur d'eau")
	var seat: Array = takes.rive_pousse.heros.kame[0].position
	assert_lt(Vector2(seat[0], seat[1]).distance_to(Vector2(boat.position[0], boat.position[2])), 3.1, "Kamé est dans la pirogue")
	assert_lt(float(takes.rive_pousse.poses.a_kame._sol[1]), 1.0)
	assert_gt(float(takes.rive_pousse.poses.a_kame._sol[1]), 0.2, "assis au-dessus du lit du fleuve, pas dedans")
	var fall: Array = takes.rive_perche.acteurs.pa_eboa
	assert_eq(str(fall[-1].get("clip", "")), "chute", "il finit étendu, pas à genoux")
	assert_false(bool(fall[-2].get("clip_fin", false)), "la chute se joue, elle ne saute pas à sa dernière image")
	assert_gt(float(fall[0].position[1]), float(seat[1]) + 3.0, "il reste sur la berge")
	var pole: Array = takes.rive_perche.objets.perche
	assert_eq(str(pole[0].acteur), "pa_eboa")
	assert_true(pole[-1].has("point"), "la perche finit dans l'eau")
	assert_lt(float(pole[-1].temps), float(fall[-1].temps))
	var thrust := (takes.rive_perche.acteurs.modou as Array).filter(func(k: Dictionary) -> bool: return str(k.pose) == "estoc")
	assert_eq(thrust.size(), 2, "le coup de lance est porté et tenu")
	assert_lt(float(thrust[0].temps), float(fall[2].temps) + 0.01, "le coup précède la chute")
	assert_eq((takes.rive_perche.plans as Array).size(), 2, "un second plan serre le coup et la chute")

func test_modou_leaves_the_tower_by_the_river() -> void:
	var jump: Array = _takes().tour_saut.acteurs.modou
	assert_eq(str(jump[-1].pose), "coule")
	assert_lt(float(_takes().tour_saut.poses.coule._sol[1]), -1.0, "il disparaît sous l'eau, il ne reste pas planté en bas")
	assert_lt(float(jump[-1].position[1]), -56.0)
	var before := false
	for step: Dictionary in _steps("ch9_11_tour"):
		if str(step.get("evenement", "")) == "combat": before = true
		if str(step.get("id", "")) == "tour_saut": assert_true(before, "le saut vient après le combat")

func test_the_feast_frames_those_who_speak() -> void:
	var takes := _takes()
	assert_eq(_framed("ch9_02_festin", takes), 5)
	for who: String in ["etonde", "villageois", "sahko"]:
		assert_true(takes.festin_table.acteurs.has(who), who)
		assert_true(takes.festin_table.inserts.has(who), who)
	var sahko := false
	for actor: Dictionary in _json("res://data/recit/declencheurs/fleuve_region.json").acteurs:
		if str(actor.id) == "sahko": sahko = str(actor.si).contains("ch9.etape=itondo")
	assert_true(sahko, "Sahko est au marché dès le festin")
	assert_eq(str(takes.festin_table.acteurs.sahko[0].pose), "yeux_bas")

## Relecture artistique : le saut se lit jusqu'à l'eau, Yao abaisse un levier, la chaîne s'enfonce à l'image.
func test_the_tower_shows_the_jump_the_lever_and_the_chain() -> void:
	var takes := _takes()
	assert_eq((takes.tour_saut.plans as Array).size(), 2)
	assert_eq(str(takes.tour_saut.objets.gerbe[0].type), "gerbe")
	assert_eq((takes.tour_levier.objets.levier as Array).size(), 2, "le levier bascule")
	var ids: Array = []
	for step: Dictionary in _steps("ch9_11_tour"):
		ids.append(str(step.get("id", "pose" if step.has("pose") else ("lieu" if step.has("lieu") else ""))))
	assert_lt(ids.find("pose"), ids.find("tour_chaine"), "la chaîne cède quand l'étape passe")
	assert_lt(ids.find("tour_chaine"), ids.find("lieu"), "on la voit avant de partir")
	var water: Dictionary = _json("res://data/regions/fleuve_recit.json").eau
	assert_eq(str(water.cede), "chaine")
	assert_gt(float(water.duree), float(takes.tour_chaine.duree), "la prise tient dans la descente")

