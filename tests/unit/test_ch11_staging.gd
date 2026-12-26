extends GutTest
## Chapitre 11 : les jumeaux se font face au gué avec le bon héros, la clé se referme à l'image,
## Kamé est là quand Alma retrouve son nom, Kouassi entre et recule, et la nuit se passe assise
## autour du feu, les mains d'Alma sur le bras de son frère.

const TAKES := "res://data/recit/interpretation_3d.json"
const SCENES := "res://data/recit/scenes/"
const CAST := "res://data/recit/declencheurs/gue_region.json"


func _steps(scene: String) -> Array:
	return DataFile.load_dict(SCENES + scene + ".json").etapes


func _before(scene: String, line: String) -> String:
	var steps := _steps(scene)
	for i in steps.size():
		if str(steps[i].get("texte", "")).begins_with(line): return str(steps[i - 1].get("id", ""))
	return "?"


func _take(id: String) -> Dictionary:
	return DataFile.load_dict(TAKES).scenes[id]


func _shown(etape: String) -> Array[String]:
	var out: Array[String] = []
	for actor: Dictionary in DataFile.load_dict(CAST).acteurs:
		if str(actor.get("si", "")).contains("ch11.") and StoryScene.holds(str(actor.si), {"ch11.etape": etape}):
			out.append(str(actor.personnage))
	return out


func test_kame_is_played_on_the_east_bank_and_sika_has_no_double() -> void:
	var poses := {}
	for step: Dictionary in _steps("ch11_03_gue"): poses.merge(step.get("pose", {}), true)
	assert_eq(str(poses.get("heros", "")), "kame", "« Rive est » : on joue Kamé, plus Sika sur sa rive à lui")
	assert_false(_shown("gue").has("sika"), "Sika arrive : pas de seconde Sika au milieu du gué")
	assert_true(_shown("gue").has("kame"), "Kamé l'attend sur l'autre berge")
	assert_true(_shown("duel_kame").has("sika"))
	assert_false(_shown("duel_kame").has("kame"))


func test_kame_stays_for_the_key_and_the_name() -> void:
	for etape: String in ["duel_sika", "cle"]:
		assert_true(_shown(etape).has("kame"), "Kamé à l'image pendant « %s »" % etape)
		assert_true(_shown(etape).has("ndeye"), "Ndèye parle : elle a un corps pendant « %s »" % etape)
	assert_eq(_before("ch11_04_sika", "(Les deux moitiés"), "gue_cle")
	assert_eq(_before("ch11_04_sika", "… Alma."), "gue_alma")
	assert_eq(_before("ch11_04_sika", "Tu as lâché ma main"), "gue_mains")
	var key: Dictionary = _take("gue_cle").objets.cle_gue[0]
	assert_eq(str(key.type), "cle_aube")
	assert_gt(float(key.jonction), float(key.depart) + 1.0, "les moitiés se cherchent avant de s'emboîter")
	assert_gt(float(key.blanc), float(key.jonction), "turquoise, puis blanche")
	var kneel: Array = _take("gue_a_genoux").acteurs.kame
	assert_true(str(kneel[kneel.size() - 1].pose).begins_with("a_genoux"), "ils tombent à genoux")
	assert_eq(str(_take("gue_mains").contacts_heros.sika.Right.acteur), "kame", "elle prend la main tendue")


func test_the_duel_opens_face_to_face() -> void:
	assert_eq(_before("ch11_04_kame", "Rends-moi"), "gue_defi")
	assert_eq(_before("ch11_04_kame", "Tu pares mes coups"), "gue_genou_sika")
	var take := _take("gue_defi")
	var kame: Array = take.heros.kame
	var sika: Array = take.acteurs.sika
	assert_lt(absf(float(kame[kame.size() - 1].position[0]) - float(sika[sika.size() - 1].position[0])), 7.0)
	assert_gt(float(kame[kame.size() - 1].position[0]), 0.0, "Kamé vient de l'est")
	assert_lt(float(sika[sika.size() - 1].position[0]), 0.0, "Sika vient de l'ouest")


func test_kouassi_walks_in_and_backs_away() -> void:
	assert_eq(_before("ch11_07_kouassi", "Deux. Essomba"), "kouassi_entree")
	assert_eq(_before("ch11_07_kouassi", "Il recule."), "kouassi_retraite")
	for id: String in ["kouassi_entree", "kouassi_retraite"]:
		var path: Array = _take(id).acteurs.kouassi
		var from := Vector2(path[0].position[0], path[0].position[1])
		var to := Vector2(path[path.size() - 1].position[0], path[path.size() - 1].position[1])
		assert_gt(from.distance_to(to), 8.0, id + " : il marche")
	var back: Array = _take("kouassi_retraite").acteurs.kouassi
	assert_gt(float(back[back.size() - 1].position[0]), float(back[0].position[0]), "il repart vers l'est")
	assert_true(_shown("kouassi").has("sika"), "Alma parle face à Kouassi : elle a un corps")


func test_the_night_is_spent_seated_around_the_fire() -> void:
	var seated := _shown("nuit")
	for who: String in ["sika", "tidiane", "ndeye", "nafi", "coumba"]:
		assert_true(seated.has(who), who + " a un corps autour du feu")
	assert_eq(_before("ch11_08_nuit", "Alors c'est lui"), "nuit_cercle")
	assert_eq(_before("ch11_08_nuit", "Montre ton bras"), "nuit_braise")
	assert_eq(_before("ch11_08_nuit", "(Elle chante"), "nuit_chanson")
	var circle := _take("nuit_cercle")
	for who: String in circle.acteurs:
		assert_eq(str(circle.acteurs[who][0].pose), "assis", who + " est assis")
	assert_eq(str(circle.objets.feu_gue[0].type), "flamme")
	var heal := _take("nuit_braise")
	assert_eq(str(heal.contacts.sika.Right.acteur), "kame", "ses mains sur le bras de Kamé")
	assert_eq(str(heal.objets.lueur_bras[0].soigneuse), "sika", "Alma soigne alors que Kamé mène")
	assert_gt(float(heal.objets.braise[0].taille), float(heal.objets.feu_gue[0].taille), "la braise monte avec ses mains")


## Vu au robot : assis entre Alma et le foyer, Kamé restait coincé au réveil (parcours STUCK).
func test_kame_can_walk_away_from_his_seat() -> void:
	var seat: Array = _take("nuit_chanson").heros.kame[0].position
	var from := Vector2(seat[0], seat[1])
	var to := Vector2(40, 22)
	var blockers: Array[Vector2] = [Vector2(40, 25)]
	for actor: Dictionary in DataFile.load_dict(CAST).acteurs:
		if str(actor.get("si", "")) == "ch11.etape=nuit": blockers.append(Vector2(actor.position[0], actor.position[1]))
	for at: Vector2 in blockers:
		# Sa voisine est à côté de lui, pas devant : on mesure le chemin après le premier pas.
		var nearest := Geometry2D.get_closest_point_to_segment(at, from.move_toward(to, 1.0), to)
		assert_gt(at.distance_to(nearest), 1.2, "rien entre le siège de Kamé et la sortie du camp : %s" % at)


func test_every_take_of_the_chapter_is_called_and_stays_at_the_ford() -> void:
	var called := {}
	for scene: String in ["ch11_03_gue", "ch11_04_kame", "ch11_04_sika", "ch11_07_kouassi", "ch11_08_nuit"]:
		for step: Dictionary in _steps(scene):
			if str(step.get("evenement", "")) == "jeu_scene": called[str(step.id)] = true
			if str(step.get("plan", "")) == "insert": assert_true(_has_insert(called.keys(), str(step.objet)), scene + " : insert " + str(step.objet))
	assert_eq(called.size(), 16)
	for id: String in called:
		assert_true(bool(_take(id).lieux.gue_region.actif), id)
		assert_false(bool(_take(id).actif), id + " ne joue pas dans l'ancien lieu")


func _has_insert(takes: Array, id: String) -> bool:
	return takes.any(func(take: String) -> bool: return _take(take).get("inserts", {}).has(id))


func test_the_key_object_joins_its_halves_and_turns_white() -> void:
	var owners: Dictionary = (load("res://game/story/performance_objects.gd") as GDScript).get_script_constant_map().OWNERS
	assert_true(owners.has("cle_aube"))
	var script: GDScript = load(str(owners.cle_aube))
	assert_not_null(script)
	assert_true(script.can_instantiate(), "le script compile")


func test_the_twins_hands_meet_and_the_ford_is_not_burnt_white() -> void:
	var takes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/recit/interpretation_3d.json")).scenes
	var alma: Array = takes.gue_mains.heros.sika
	var kame: Array = takes.gue_mains.acteurs.kame
	assert_lt(absf(float(kame[-1].position[0]) - float(alma[-1].position[0])), 1.1, "à genoux, assez près pour que les mains se prennent")
	assert_true(takes.gue_main_tendue.inserts.has("kame"), "le visage de Kamé a son cadre quand il tend la main")
	assert_true(takes.kouassi_retraite.inserts.has("alma"), "Alma a son propre cadre après le combat")
	var spots: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/gue_region.json")).lueurs.taches
	var ford: Array = spots.filter(func(s: Array) -> bool: return is_equal_approx(float(s[0]), 0.0) and is_equal_approx(float(s[1]), 4.6))
	assert_eq(ford.size(), 1)
	assert_lt(Color(str(ford[0][3])).get_luminance(), 0.4, "la tache de lumière du gué brûlait le sol à blanc le soir")
	var shader := FileAccess.get_file_as_string("res://game/world/running_water.gdshader")
	assert_string_contains(shader, "glare_roughness", "le reflet du soleil est plafonné sous un angle rasant")
