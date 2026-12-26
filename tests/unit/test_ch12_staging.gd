extends GutTest
## Chapitre 12 : ceux qui parlent ont un corps et un cadre (la novice, le geôlier, Bakary, le
## garde, le messager), et les gestes écrits se jouent (le ciseau tendu, le nom gravé, l'eau versée).

const SCENES := {
	"ch12_01_camp": 8, "ch12_aya_01_portes": 5, "ch12_aya_02_chambre": 9, "ch12_aya_03_tombeau": 5,
	"ch12_awa_01_patrouille": 2, "ch12_mariam_05_geoles": 3, "ch12_mariam_06_liberee": 4,
	"ch12_bakary_camp": 5, "ch12_fin": 4,
}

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

func _cast(file: String) -> Dictionary:
	var by_scene := {}
	for actor: Dictionary in _json("res://data/recit/declencheurs/%s.json" % file).acteurs:
		by_scene[str(actor.personnage) + "@" + str(actor.get("pendant", ""))] = actor
	return by_scene

func test_every_reworked_scene_frames_its_speakers() -> void:
	var takes := _takes()
	for scene: String in SCENES:
		assert_gte(_framed(scene, takes), int(SCENES[scene]), scene)

func test_those_who_speak_have_a_body() -> void:
	assert_true(_cast("portes_veilleuses.ch12").has("novice@ch12_aya_01_portes"))
	assert_true(_cast("portes_veilleuses.ch12").has("mere_aya@ch12_aya_03_tombeau"))
	assert_true(_cast("geoles_palais").has("geolier@ch12_mariam_05_geoles"))
	assert_true(_cast("gue_region").has("bakary@ch12_bakary_camp"))
	assert_true(_cast("gue_region").has("messager@ch12_fin"))
	assert_true(_cast("capitale_region").has("garde_lance@ch12_awa_01_patrouille"))

func test_the_written_gestures_are_played() -> void:
	var takes := _takes()
	assert_eq(str(takes.aya_ciseau.acteurs.mere_aya[-1].pose), "tend", "Aya tend le ciseau")
	assert_eq(str(takes.aya_ciseau.acteurs.sika[-1].pose), "recoit")
	assert_eq(str(takes.aya_face.objets.visage[0].type), "lueur", "les visages sortent de l'ombre")
	var carve: Array = takes.tombeau_grave.acteurs.sika
	assert_gt(carve.size(), 6, "elle grave lettre après lettre")
	assert_true(takes.tombeau_grave.poses.grave_a.has("LeftLeg"), "à genoux devant la pierre")
	assert_eq(str(takes.tombeau_eau.heros.kame[-1].pose), "verse")
	assert_eq(str(takes.tombeau_eau.objets.eau[0].type), "lueur", "l'eau s'allume")
	assert_gt(float(takes.tombeau_eau.objets.eau[0].temps), float(takes.tombeau_eau.heros.kame[2].temps), "après le geste")
	assert_eq(str(takes.portes_ecart.acteurs.novice[-1].pose), "invite")
	var first: Array = takes.portes_ecart.acteurs.novice[0].position
	var last: Array = takes.portes_ecart.acteurs.novice[-1].position
	assert_gt(Vector2(first[0], first[1]).distance_to(Vector2(last[0], last[1])), 1.0, "elle s'écarte")

func test_bakary_and_the_messenger_arrive() -> void:
	var takes := _takes()
	var walk: Array = takes.camp_bakary.acteurs.bakary
	assert_gt(Vector2(walk[0].position[0], walk[0].position[1]).distance_to(Vector2(walk[1].position[0], walk[1].position[1])), 4.0, "il vient seul")
	assert_false(takes.camp_bakary.has("objets"), "sans sa lance")
	assert_eq(str(takes.camp_collier.acteurs.bakary[-1].pose), "tete_basse")
	assert_eq(str(takes.fin_messager.allures.messager), "run")
	assert_eq(str(takes.fin_messager.acteurs.messager[-1].pose), "essouffle", "hors d'haleine")
	assert_eq(str(takes.fin_redresse.acteurs.messager[-1].pose), "redresse")
	assert_true(takes.fin_redresse.inserts.has("allee"), "Kamé regarde l'allée des bannières")
	assert_eq(str(takes.patrouille_halte.acteurs.garde_lance[-1].pose), "halte")
	assert_eq(str(takes.geoles_garde.acteurs.geolier[-1].pose), "garde")
	assert_eq(str(takes.geoles_mariam.acteurs.mariam[0].pose), "assise", "elle se redresse contre le mur")
	assert_eq(str(takes.geoles_mariam.acteurs.mariam[-1].pose), "")
