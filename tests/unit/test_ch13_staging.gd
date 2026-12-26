extends GutTest
## Chapitre 13 : la fille de la sage-femme a un corps, le serment au feu se joue, le garde sort
## avec sa lampe, et la chambre scellée se rallume avant qu'on y lise le testament.

const SCENES := {"ch13_01_preuve": 5, "ch13_01_serment": 2, "ch13_03_couloir": 2, "ch13_03_garde": 3, "ch13_04_chambre": 9}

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
		if str(step.get("plan", "")) == "insert":
			assert_true(current.get("inserts", {}).has(str(step.objet)), scene + " : cadre " + str(step.objet))
			count += 1
	return count

func test_every_reworked_scene_frames_its_speakers() -> void:
	var takes := _takes()
	for scene: String in SCENES:
		assert_gte(_framed(scene, takes), int(SCENES[scene]), scene)

func test_the_midwife_s_daughter_and_the_guard_have_a_body() -> void:
	var models := _json("res://data/personnages/modeles.json")
	var daughter: Dictionary = _json("res://data/recit/declencheurs/mbanda.ch13.json").acteurs[0]
	assert_true(models.has(str(daughter.get("corps", ""))), "plus de gélule à la place de la fille de la sage-femme")
	var guard: Dictionary = {}
	for actor: Dictionary in _json("res://data/recit/declencheurs/couloir_sans_lune.json").acteurs:
		if str(actor.get("pendant", "")) == "ch13_03_garde": guard = actor
	assert_eq(str(guard.get("personnage", "")), "garde_lance")
	assert_true(models.has(str(guard.get("corps", ""))))
	var takes := _takes()
	assert_eq(str(takes.couloir_garde.acteurs.garde_lance[-1].pose), "lampe")
	assert_eq(str(takes.couloir_garde.objets.lampe[0].type), "lueur", "une lampe à la main")
	var after: Array = takes.couloir_souffle.heros.kame
	assert_gt(float(after[-1].position[1]), float(takes.couloir_souffle.acteurs.sika[0].position[1]), "après le combat, Kamé vient du côté de la caméra : Alma lui fait face")
	assert_eq(str(takes.couloir_souffle.acteurs.garde_lance[-1].pose), "a_terre", "le garde battu ne reste pas debout")

func test_the_proof_and_the_oath_are_played() -> void:
	var takes := _takes()
	assert_eq(str(takes.mbanda_fille.acteurs.fille_sage_femme[-1].pose), "tend")
	assert_eq(str(takes.mbanda_lit.objets.feuille[0].acteur), "sika", "Alma déplie la feuille")
	assert_eq(float(takes.mbanda_lit.objets.feuille[-1].ouverture), 1.0)
	assert_eq(str(takes.camp_braises.heros.kame[-1].pose), "main_feu")
	assert_eq(str(takes.camp_fil.acteurs.sika[-1].pose), "noue")
	assert_true(takes.camp_fil.inserts.has("mains"))

func test_the_sealed_room_lights_up_then_gives_the_will_and_the_weapon() -> void:
	var takes := _takes()
	var room: Dictionary = takes.scellee_cle
	assert_eq(str(room.objets.cle[0].type), "cle_aube")
	var colours := {}
	var last := 0.0
	for key: String in room.objets:
		if not key.begins_with("glyphe_"): continue
		var light: Dictionary = room.objets[key][0]
		colours[str(light.couleur)] = true
		assert_gt(float(light.temps), float(room.objets.cle[0].jonction), "les glyphes après la jonction")
		last = maxf(last, float(light.temps))
	assert_eq(colours.size(), 2, "turquoise et or")
	assert_lt(last, float(room.duree))
	var table := false
	for piece: Dictionary in _json("res://data/lieux/chambre_scellee.json").batisses:
		if str(piece.id) == "table_roi": table = true
	assert_true(table, "la table de pierre existe")
	assert_eq(str(takes.scellee_lit.objets.testament[0].type), "lettre")
	var weapon: Array = takes.scellee_arme.objets.arme_roi
	assert_true(weapon[0].has("point"), "posée sur la table")
	assert_eq(str(weapon[-1].acteur), "kame", "puis dans sa main")
	assert_eq(str(takes.scellee_arme.heros.kame[-1].pose), "arme")


func test_the_oath_is_played_at_night_in_its_own_scene() -> void:
	# Le carton dit « Le soir, au feu de camp » : le lieu doit se rallumer de nuit, donc la scène se coupe.
	var proof: Array = _json("res://data/recit/scenes/ch13_01_preuve.json").etapes
	assert_eq(str(proof[-1].get("lieu", "")), "mbanda")
	assert_eq(str(proof[-1].get("moment", "")), "nuit")
	assert_false(JSON.stringify(proof).contains("camp_fil"))
	var found := false
	for trigger: Dictionary in _json("res://data/recit/declencheurs/mbanda.ch13.json").declencheurs:
		if str(trigger.recit) == "ch13_01_serment":
			found = bool(trigger.get("arrivee", false)) and str(trigger.si) == "ch13.etape=serment"
	assert_true(found)
	var oath := JSON.stringify(_json("res://data/recit/scenes/ch13_01_serment.json").etapes)
	assert_true(oath.contains("\"ch13.etape\":\"porte\""), "la suite du chapitre s'ouvre après le serment")
	var takes := _takes()
	var gap := absf(float(takes.camp_fil.heros.kame[-1].position[0]) - float(takes.camp_fil.acteurs.sika[-1].position[0]))
	assert_lt(gap, 0.9, "les poignets se touchent pour le fil")
