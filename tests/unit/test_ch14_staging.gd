extends GutTest
## Chapitre 14, le siège : la lance du père se plante et se lève, Bakary et Étondè ont un corps,
## et l'être cher de la partie (il change d'un joueur à l'autre) se jette devant les flèches.

const SCENES := {"ch14_01_conseil": 3, "ch14_02_plaine": 3, "ch14_04_porte": 1, "ch14_05_jonction": 6}
const DynamicCast := preload("res://game/story/performance_dynamic_cast.gd")
const DEAR := "@fin.etre_cher|fin.etre_cher_blesse"

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _takes() -> Dictionary:
	return _json("res://data/recit/interpretation_3d.json").scenes

func _framed(scene: String, takes: Dictionary) -> int:
	var count := 0
	var current: Dictionary = {}
	for step: Dictionary in _json("res://data/recit/scenes/%s.json" % scene).etapes:
		if str(step.get("evenement", "")) == "jeu_scene":
			assert_true(takes.has(str(step.id)), scene + " : prise " + str(step.id))
			current = takes.get(str(step.id), {})
			assert_true(current.has("plans"), str(step.id) + " : une prise sans plan arrête le jeu")
		if str(step.get("plan", "")) == "insert":
			assert_true(current.get("inserts", {}).has(str(step.objet)), scene + " : cadre " + str(step.objet))
			count += 1
	return count

func test_every_reworked_scene_frames_its_speakers() -> void:
	var takes := _takes()
	for scene: String in SCENES:
		assert_gte(_framed(scene, takes), int(SCENES[scene]), scene)

func test_the_dear_one_of_this_save_plays_the_sacrifice() -> void:
	var spec: Dictionary = _takes().jonction_fleches.duplicate(true)
	assert_true(spec.acteurs.has(DEAR), "la prise nomme l'être cher par son drapeau")
	DynamicCast.resolve(spec, {"fin.etre_cher": "nafi"})
	assert_true(spec.acteurs.has("nafi"), "le drapeau désigne l'acteur")
	assert_eq(str(spec.acteurs.nafi[-1].clip), "chute", "il tombe étendu, pas à genoux")
	assert_eq(str(spec.contacts_heros.kame.Right.acteur), "nafi", "la main de Kamé le touche")
	var run: Dictionary = _takes().jonction_interpose.duplicate(true)
	DynamicCast.resolve(run, {"fin.etre_cher": "nafi"})
	assert_true(bool(run.pieds_au_sol.nafi), "ses réglages le suivent")
	assert_false(spec.acteurs.has(DEAR))
	var hurt: Dictionary = _takes().jonction_leve.duplicate(true)
	DynamicCast.resolve(hurt, {"fin.etre_cher": "", "fin.etre_cher_blesse": "tidiane"})
	assert_eq(str(hurt.acteurs.tidiane[-1].pose), "", "blessé, il se relève")
	var nobody: Dictionary = _takes().jonction_fleches.duplicate(true)
	DynamicCast.resolve(nobody, {})
	assert_eq(nobody.acteurs.keys(), ["sika"], "sans être cher, personne ne tombe")
	assert_false((nobody.contacts_heros.kame as Dictionary).has("Right"), "ni main tendue vers personne")
	var before: Dictionary = _takes().jonction_interpose
	assert_eq(str(before.acteurs[DEAR][-1].pose), "bras", "il s'interpose bras écartés avant la volée")
	assert_eq(str(_takes().plaine_bakary.objets.bouclier[0].arme), "bouclier")
	assert_eq(str(_takes().porte_tombe.acteurs.etonde[-1].clip), "chute")

func test_every_possible_dear_one_has_a_body_at_the_junction() -> void:
	var cast: Array = _json("res://data/recit/declencheurs/capitale_region.json").acteurs
	var models: Dictionary = _json("res://data/personnages/modeles.json")
	for who: String in _json("res://data/armee/fins.json").etre_cher.ordre:
		var found: Array = cast.filter(func(a: Dictionary) -> bool: return str(a.id) == "cher_" + who)
		assert_eq(found.size(), 1, who + " : un corps à la jonction")
		if found.is_empty(): continue
		assert_true(models.has(str(found[0].corps)), who + " : modèle")
		assert_eq(str(found[0].pendant), "ch14_05_jonction")
		assert_string_contains(str(found[0].si), "fin.etre_cher_blesse=" + who)

func test_bakary_etonde_and_ahou_have_a_body_only_when_they_came() -> void:
	var city: Array = _json("res://data/recit/declencheurs/capitale_region.json").acteurs
	var camp: Array = _json("res://data/recit/declencheurs/gue_region.json").acteurs
	var wanted := {"bakary_plaine": "bakary.change_de_camp", "etonde_porte": "serment.grand_fleuve=jure", "ahou_conseil": "unite.veilleuses"}
	for id: String in wanted:
		var found: Array = (city + camp).filter(func(a: Dictionary) -> bool: return str(a.id) == id)
		assert_eq(found.size(), 1, id)
		if not found.is_empty(): assert_string_contains(str(found[0].si), str(wanted[id]))

func test_the_father_s_spear_is_planted_then_raised() -> void:
	var takes := _takes()
	var planted: Array = takes.conseil_lance.objets.lance_pere
	assert_eq(str(planted[0].acteur), "kame")
	assert_true(planted[-1].has("point"), "la lance reste plantée devant la tente")
	assert_eq(str(takes.plaine_lance.heros.kame[-1].pose), "leve")
	assert_eq(str(takes.plaine_repos.heros.kame[-1].pose), "", "le bras retombe avant la bataille")
	assert_eq(str(takes.porte_tombe.acteurs.etonde[-1].clip), "chute")


## Relecture du 27/12 : le blessé passait de couché à accroupi en deux images, texte en retard.
func test_the_wounded_is_healed_then_rises_behind_a_cut() -> void:
	var takes := _takes()
	assert_lt(float(takes.jonction_releve.duree), 3.0, "le soin seul, avant la réplique")
	assert_eq((takes.jonction_leve.plans as Array).size(), 2, "une coupe sur Alma cache le passage à la pose assise")
	var scene: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/recit/scenes/ch14_05_jonction.json"))
	var ids: Array = []
	for step: Dictionary in scene.etapes:
		if str(step.get("evenement", "")) == "jeu_scene": ids.append(str(step.id))
	assert_true(ids.find("jonction_leve") > ids.find("jonction_releve"), "il se relève après la réplique du soin")

