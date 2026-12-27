extends GutTest
## Chapitre 10 : le tribut, le soin de Tamo, la Pierre du serment et le Feu-signal
## se voient à l'image au lieu d'être racontés sur le visage de Sika.

const TAKES := "res://data/recit/interpretation_3d.json"
const SCENES := "res://data/recit/scenes/"


func _before(scene: String, line: String) -> String:
	var steps: Array = DataFile.load_dict(SCENES + scene + ".json").etapes
	for i in steps.size():
		if str(steps[i].get("texte", "")).begins_with(line): return str(steps[i - 1].get("id", ""))
	return "?"


func _take(id: String) -> Dictionary:
	return DataFile.load_dict(TAKES).scenes[id]


func test_the_collector_strikes_the_shepherd_on_screen() -> void:
	assert_eq(_before("ch10_03_tribut", "(En bas, devant"), "tribut_corde")
	assert_eq(_before("ch10_03_tribut", "(Le berger ne lâche pas"), "tribut_coup")
	var take := _take("tribut_coup")
	var blows := 0
	for key: Dictionary in take.acteurs.collecteur_a:
		if str(key.pose) == "frappe": blows += 1
	assert_eq(blows, 2, "il frappe, et frappe encore")
	assert_eq(str(take.objets.baton_collecteur[0].arme), "perche", "une perche nue, pas le bâton de Sika")
	var tamo: Array = take.acteurs.tamo
	assert_eq(str(tamo[tamo.size() - 1].pose), "a_terre")
	var leaving: Array = take.acteurs.collecteur_a
	assert_gt(Vector2(leaving[0].position[0], leaving[0].position[1]).distance_to(Vector2(leaving[leaving.size() - 1].position[0], leaving[leaving.size() - 1].position[1])), 6.0, "ils s'en vont")


func test_sika_heals_tamo_with_her_hands_on_him() -> void:
	assert_eq(_before("ch10_03_tamo", "(Elle pose les mains"), "tamo_soin")
	var take := _take("tamo_soin")
	assert_eq(str(take.contacts_heros.sika.Right.acteur), "tamo")
	assert_eq(str(take.objets.lueur_tamo[0].type), "soin")


func test_the_oath_stone_lights_up_under_her_palm_and_the_eagle_comes() -> void:
	assert_eq(_before("ch10_06_fragment", "(Elle pose la paume"), "pierre_paume")
	assert_eq(_before("ch10_06_fragment", "(Une ombre passe"), "pierre_aigle")
	assert_eq(_before("ch10_06_fragment", "(L'aigle se pose"), "pierre_aigle_pose")
	var touch := _take("pierre_paume")
	assert_true(touch.contacts.sika.Right.has("point"), "la paume va à la pierre")
	assert_eq(str(touch.objets.glyphes_pierre[0].type), "glyphes")
	var dive: Array = _take("pierre_aigle").objets.grand_aigle[0].images
	assert_gt(float(dive[0].hauteur), float(dive[dive.size() - 1].hauteur) + 8.0, "il descend du ciel")
	assert_gt(float(_take("pierre_aigle_pose").objets.grand_aigle[0].images[0].hauteur), 5.0, "posé au sommet de la Pierre")


func test_the_signal_fire_is_lit_and_the_next_ridge_answers() -> void:
	assert_eq(_before("ch10_11_ngambi", "(Ngambi recule"), "ngambi_fuite")
	assert_eq(_before("ch10_11_ngambi", "(Au sommet"), "feu_cle")
	assert_eq(_before("ch10_11_ngambi", "(Une grande flamme"), "feu_flamme")
	var fire: Dictionary = _take("feu_flamme").objets
	assert_eq(str(fire.feu_col[0].type), "flamme")
	assert_gt(float(fire.feu_fort[0].temps), float(fire.feu_col[0].temps) + 2.0, "la crête suivante répond après")
	var key: Array = _take("feu_cle").heros.sika
	assert_eq(str(key[key.size() - 1].pose), "cle_levee")
	var cast: Array = DataFile.load_dict("res://data/recit/declencheurs/terres_region.json").acteurs
	var ngambi: Dictionary = cast.filter(func(a: Dictionary) -> bool: return str(a.id) == "ngambi")[0]
	assert_false(str(ngambi.si).contains("combat.ngambi"), "elle reste à l'image après sa défaite, le temps de fuir")


func test_companions_are_kept_out_of_the_frame() -> void:
	for id: String in ["ngambi_fuite", "feu_cle", "feu_flamme", "pierre_paume", "pierre_aigle"]:
		assert_true(_take(id).acteurs.has("coumba"), id + " range les compagnons")


func test_flame_object_is_registered() -> void:
	var owners: Dictionary = (load("res://game/story/performance_objects.gd") as GDScript).get_script_constant_map().OWNERS
	assert_true(owners.has("flamme"))
	assert_true(ResourceLoader.exists(str(owners.flamme)))


## Relecture artistique : personne ne traverse Sika agenouillée, Ndèye et Sika ont leur cadre,
## et les crêtes répondent en deux plans serrés.
func test_review_fixes_hold() -> void:
	var takes: Dictionary = DataFile.load_dict(TAKES).scenes
	for who: String in ["ndeye", "coumba", "yande"]:
		assert_true(takes.tamo_soin.acteurs.has(who), who + " a sa place pendant le soin")
	assert_true(takes.tribut_corde.inserts.has("ndeye"))
	assert_true(takes.feu_flamme.inserts.has("sika"))
	var answers: Array = takes.feu_flamme.plans.filter(func(p: Dictionary) -> bool: return float(p.champ) <= 20.0)
	assert_eq(answers.size(), 2, "le fort puis la Pierre, en longue focale")

