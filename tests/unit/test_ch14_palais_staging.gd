extends GutTest
## Chapitre 14, le palais : l'antichambre est jouée par des corps (Ebongué et Ngono n'étaient que des
## volumes gris), la mort d'Essomba se lit à hauteur de visage, et les fins ont leur dernier geste.

const TAKES_PATH := "res://data/recit/interpretation_3d.json"
const SCENES := "res://data/recit/scenes/%s.json"
const ANTECHAMBER: Array[String] = ["antichambre_entree", "antichambre_poignard", "antichambre_ngono",
	"antichambre_fils", "antichambre_retrait_main", "antichambre_coup", "antichambre_akissi", "antichambre_range"]
const ENDINGS: Array[String] = ["exil_trone", "exil_colonne", "couronnement_fete", "couronnement_mains"]


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary


func _takes() -> Dictionary:
	return _json(TAKES_PATH).scenes as Dictionary


func test_ebongue_and_ngono_have_a_body() -> void:
	var models := _json("res://data/personnages/modeles.json")
	for who: String in ["ebongue", "ngono"]:
		assert_true(models.has(who), who)
		if not models.has(who):
			continue
		assert_true(ResourceLoader.exists(str(models[who].model)), who + " : modèle")
		assert_true(ResourceLoader.exists(str(models[who].tenue)), who + " : tenue")


func test_every_new_take_is_playable() -> void:
	var takes := _takes()
	for id: String in ANTECHAMBER + ENDINGS:
		assert_true(takes.has(id), id)
		if not takes.has(id):
			continue
		var take := takes[id] as Dictionary
		assert_false((take.get("plans", []) as Array).is_empty(), id + " : une prise sans plan arrête le script")
		for group: String in ["acteurs", "heros"]:
			for who: String in (take.get(group, {}) as Dictionary):
				for frame: Dictionary in take[group][who]:
					var pose := str(frame.get("pose", ""))
					assert_true(pose == "" or (take.get("poses", {}) as Dictionary).has(pose), "%s : pose %s" % [id, pose])


func test_scene_lines_use_inserts_of_the_take_just_played() -> void:
	var takes := _takes()
	for scene_id: String in ["ch14_palais_02_antichambre", "ch14_palais_04_duel", "ch14_palais_06_exil",
			"ch14_palais_06_couronnement"]:
		var last := ""
		var framed := 0
		for step: Dictionary in _json(SCENES % scene_id).etapes:
			if str(step.get("evenement", "")) == "jeu_scene":
				last = str(step.id)
			if str(step.get("plan", "")) != "insert" or scene_id == "ch14_palais_06_prix_fort":
				continue
			framed += 1
			assert_true(takes.has(last), "%s : prise %s" % [scene_id, last])
			if takes.has(last):
				assert_true((takes[last].get("inserts", {}) as Dictionary).has(str(step.objet)),
					"%s : cadre %s absent de %s" % [scene_id, step.objet, last])
		assert_gt(framed, 1, scene_id)


func test_antechamber_plays_the_stabbing_in_order() -> void:
	var played: Array[String] = []
	for step: Dictionary in _json(SCENES % "ch14_palais_02_antichambre").etapes:
		if str(step.get("evenement", "")) == "jeu_scene":
			played.append(str(step.id))
	assert_eq(played, ANTECHAMBER)
	var takes := _takes()
	assert_eq(str(takes.antichambre_poignard.objets.poignard[0].arme), "couteau")
	assert_eq(str((takes.antichambre_ngono.acteurs.ngono as Array).back().clip), "chute", "Ngono tombe étendue")
	assert_eq(str((takes.antichambre_coup.acteurs.ebongue as Array).back().clip), "chute")
	assert_eq(str(takes.antichambre_coup.objets.lame[0].acteur), "essomba", "on voit qui frappe")
	assert_eq(str(takes.antichambre_fils.contacts.essomba.Right.acteur), "ngono", "la main tenue est jouée")
	assert_true(ResourceLoader.exists(str(takes.couronnement_mains.objets.couronne[0].modele)), "la couronne existe")
	assert_true(takes.couronnement_mains.contacts.sika.has("Right") and takes.couronnement_mains.contacts_heros.kame.has("Left"), "les mains se tiennent")


func test_trigger_bodies_start_where_the_first_take_puts_them() -> void:
	var first := _takes().antichambre_entree as Dictionary
	for actor: Dictionary in _json("res://data/recit/declencheurs/antichambre_trone.json").acteurs:
		var who := str(actor.personnage)
		if who == "akissi":
			assert_eq(str(actor.si), "ch14.palais=antichambre", "Akissi suit Essomba : elle ne revient pas à la porte")
		var start: Array = first.acteurs[who][0].position
		assert_almost_eq(float(actor.position[0]), float(start[0]), 0.01, who)
		assert_almost_eq(float(actor.position[1]), float(start[1]), 0.01, who)


func test_exile_king_sits_with_the_letter() -> void:
	var take := _takes().exil_trone as Dictionary
	assert_eq(str(take.acteurs.essomba[0].pose), "assis_trone")
	assert_true(ResourceLoader.exists(str(take.objets.lettre_roi[0].modele)), "la lettre est une feuille tenue en main")
	assert_eq(str(take.objets.lettre_roi[0].acteur), "essomba")
	assert_almost_eq(float(take.hauteurs.essomba), 1.0, 0.01, "le sol du lieu ignore l'estrade et le siège")


## Relecture du 27/12 : armes hors de la main, couronne en lingot à la tempe, visage d'Essomba à l'envers.
func test_third_round_keeps_weapons_in_fists_and_the_crown_on_the_head() -> void:
	var takes := _takes()
	for pose: String in ["garde", "leve", "coup", "bas"]:
		assert_true((takes.antichambre_coup.poses[pose] as Dictionary).has("_poing_Right"), pose + " : poing fermé sur le sabre")
	assert_true((takes.antichambre_poignard.poses.frappe as Dictionary).has("_poing_Right"), "poing fermé sur le poignard")
	for frame: Dictionary in takes.antichambre_coup.acteurs.essomba:
		assert_ne(str(frame.pose), "", "Essomba ne lâche jamais sa garde, la lame reste lisible")
	var fallen: Array = takes.antichambre_coup.acteurs.ebongue[-1].position
	var king: Array = takes.antichambre_coup.acteurs.essomba[-1].position
	assert_gt(Vector2(fallen[0], fallen[1]).distance_to(Vector2(king[0], king[1])), 2.0, "Essomba n'a pas les pieds dans le corps")
	for id: String in ["couronnement_fete", "couronnement_mains"]:
		assert_true(bool(takes[id].objets.couronne[0].get("repos", false)), id + " : la couronne suit la tête")
	assert_true((takes.couronnement_mains.contacts.sika as Dictionary).has("Right"), "la main d'Alma rejoint celle de Kamé")
	var eye: Array = takes.essomba_dernier_souffle.inserts.essomba_sol.de
	assert_gt(float(eye[2]), -0.5, "caméra du côté des pieds : le visage se lit à l'endroit")


## Cinquième tour : la chute couche Ngono ; la poser sur ses pieds lui enfonçait la tête dans le tapis.
func test_the_fallen_queen_is_not_grounded_by_her_feet_and_wears_her_face() -> void:
	var takes := _takes()
	for id: String in ["antichambre_ngono", "antichambre_fils", "antichambre_retrait_main", "antichambre_coup", "antichambre_akissi", "antichambre_range"]:
		assert_false((takes[id].get("pieds_au_sol", {}) as Dictionary).has("ngono"), id + " : le corps couché n'est pas recalé sur ses pieds")
	var view: Dictionary = takes.antichambre_fils.inserts.ngono
	assert_gt(float(view.de[1])-float(view.point[1]), .6, "la caméra dégage le visage au-dessus du corps couché")
	assert_gt(float(view.de[2]), -2.64, "caméra devant la tête, pas derrière la calotte")
	var king_view: Dictionary = takes.essomba_dernier_souffle.inserts.essomba_sol
	assert_gt(float(king_view.de[1]) - float(king_view.point[1]), .9, "vue plongeante : l’armure ne cache pas le visage couché")
	for id: String in ["antichambre_entree", "antichambre_ngono", "antichambre_fils"]:
		assert_eq(str(takes[id].objets.sabre_ceinture[0].os), "Hips", id + " : le sabre est à la ceinture avant d'être tiré")



func test_the_real_palace_entries_request_the_siege_light() -> void:
	for id: String in ["ch14_palais_03_porte","ch14_palais_vers_salle"]:
		var scene := StoryCatalog.shared().scene(id)
		var entries := 0
		for step: Dictionary in scene.steps:
			if step.get("lieu","") != "salle_du_trone": continue
			entries += 1
			assert_eq(str(step.get("eclairage","")),"siege","le parcours réel doit prendre la variante, pas seulement le banc")
		assert_eq(entries,1,id+": une entrée dans la salle")
