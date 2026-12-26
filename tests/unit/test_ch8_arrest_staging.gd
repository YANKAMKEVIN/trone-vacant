extends GutTest
## Chapitre 8, bois sacré : l'arrestation de Zoa se voit, Bakary regarde Sika à sa hauteur,
## et Kassoum est filmé lui-même quand il crie ses ordres.

const TAKES := "res://data/recit/interpretation_3d.json"
const SCENES := "res://data/recit/scenes/"


func _before(scene: String, line: String) -> String:
	var steps: Array = DataFile.load_dict(SCENES + scene + ".json").etapes
	for i in steps.size():
		if str(steps[i].get("texte", "")).begins_with(line): return str(steps[i - 1].get("id", ""))
	return "?"


func test_bakary_walks_in_with_two_men() -> void:
	assert_eq(_before("ch8_11_zoa_bois", "(Bakary entre"), "bois_entree")
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.bois_entree
	var walk: Array = take.acteurs.bakary
	assert_gt(Vector2(walk[0].position[0], walk[0].position[1]).distance_to(Vector2(walk[1].position[0], walk[1].position[1])), 4.0, "il entre à pied, il n'est pas déjà là")
	for man: String in ["bois_homme_a", "bois_homme_b"]:
		assert_true(take.acteurs.has(man), man + " entre derrière lui")
	var cast: Array = DataFile.load_dict("res://data/recit/declencheurs/foret_region.json").acteurs
	var men := cast.filter(func(a: Dictionary) -> bool: return str(a.id).begins_with("bois_homme_"))
	assert_eq(men.size(), 2)
	for man: Dictionary in men:
		assert_string_contains(str(man.si), "zoa_vaincu", "ils n'apparaissent qu'après le combat")


func test_zoa_is_seized_and_brought_to_his_knees() -> void:
	assert_eq(_before("ch8_11_zoa_bois", "Le général Essomba saura que tu as laissé"), "bois_chaines")
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.bois_chaines
	assert_eq(str(take.contacts.bois_homme_a.values()[0].acteur), "zoa")
	assert_eq(str(take.contacts.bois_homme_b.values()[0].acteur), "zoa")
	var zoa: Array = take.acteurs.zoa
	assert_eq(str(zoa[zoa.size() - 1].pose), "tenu")
	assert_gt(float(take.poses.tenu.LeftLeg[0]), 100.0, "à genoux")


func test_bakary_looks_at_sika_and_she_gets_her_reverse_shot() -> void:
	assert_eq(_before("ch8_11_zoa_bois", "(Il regarde Sika"), "bois_regard")
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.bois_regard
	var bakary: Array = take.acteurs.bakary
	assert_eq(str(bakary[bakary.size() - 1].regard), "sika")
	assert_eq(take.plans.size(), 2, "champ puis contrechamp")
	var eye: Dictionary = take.inserts.bakary
	assert_almost_eq(float(eye.de[1]), float(eye.point[1]), 0.15, "caméra à hauteur de regard, pas vers le ciel")


func test_kassoum_is_the_one_on_screen_when_he_shouts() -> void:
	assert_eq(_before("ch8_05_camp", "Yandé ! Qui"), "camp_cri")
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.camp_cri
	var post: Array = take.acteurs.kassoum[0].position
	var eye: Array = take.inserts.kassoum.de
	assert_lt(Vector2(post[0], post[1]).distance_to(Vector2(eye[0], eye[2])), 4.5, "plan moyen pris près de lui, pas à treize mètres")
	assert_gt(float(take.appoint), 1.0, "son visage reçoit une lumière d'appoint")


func test_the_peace_branch_gets_the_same_arrest() -> void:
	assert_eq(_before("ch8_11_zoa_clairiere", "(Bakary entre"), "clairiere_entree")
	assert_eq(_before("ch8_11_zoa_clairiere", "Le général Essomba saura que tu as laissé"), "clairiere_chaines")
	assert_eq(_before("ch8_11_zoa_clairiere", "(Il regarde Sika"), "clairiere_regard")
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.clairiere_chaines
	assert_eq(str(take.contacts.clairiere_homme_a.values()[0].acteur), "zoa")


func test_two_soldiers_of_the_same_role_answer_to_their_own_id() -> void:
	var source := FileAccess.get_file_as_string("res://game/story/staging_cast.gd")
	assert_string_contains(source, 'str(m.get("id", ""))')
