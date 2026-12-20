extends GutTest
## Sons branchés par la donnée (`data/audio/declencheurs.json`, [SoundCues]) : portes des lieux,
## cloche des gardes, sons d'étape de récit, coups de masse et de lance. Aucun son réel n'est joué :
## le lecteur est remplacé par un enregistreur.

var played: Array[String] = []


func before_each() -> void:
	played.clear()
	SoundCues.sink = func(id: String) -> void: played.append(id)


func after_each() -> void:
	SoundCues.sink = Callable()


func test_every_referenced_sound_exists() -> void:
	var catalog := AudioCatalog.load_default()
	var ids: Array[String] = []
	for family: Dictionary in SoundCues.data().portes.familles.values():
		ids.append(str(family.ouvrir))
		ids.append(str(family.fermer))
	for id: String in SoundCues.data().alerte.garde.values():
		ids.append(id)
	for id in ids:
		if not id.is_empty():
			assert_false(catalog.sound(id).is_empty(), "son inconnu : %s" % id)


func test_wooden_door_opens_then_closes() -> void:
	assert_eq(SoundCues.door("grande_cour", "appartements_aube", "ouvrir"), "porte_pierre_grande", "la pierre l'emporte")
	assert_eq(SoundCues.door("jardins_fleuve", "maison_soins", "ouvrir"), "porte_bois_ouvrir")
	assert_eq(SoundCues.door("jardins_fleuve", "maison_soins", "fermer"), "porte_bois_fermer")
	assert_true(SoundCues.play_door("jardins_fleuve", "maison_soins", "ouvrir"))
	assert_true(SoundCues.play_door("maison_soins", "jardins_fleuve", "fermer"))
	assert_eq(played, ["porte_bois_ouvrir", "porte_bois_fermer"] as Array[String])


func test_great_stone_door_for_palace_throne_and_sealed_chamber() -> void:
	for place in ["salle_du_trone", "antichambre_trone", "chambre_scellee", "grande_cour"]:
		assert_eq(SoundCues.door("couloir_sans_lune", place, "ouvrir"), "porte_pierre_grande", place)
		assert_eq(SoundCues.door(place, "couloir_sans_lune", "ouvrir"), "porte_pierre_grande", place)


func test_no_sound_when_no_door() -> void:
	assert_eq(SoundCues.door("plaine_siege", "breche_sud", "ouvrir"), "", "plein air à plein air")
	assert_eq(SoundCues.door("lieu_inconnu", "autre_inconnu", "fermer"), "")
	assert_false(SoundCues.play_door("plaine_siege", "breche_sud", "ouvrir"))
	assert_eq(SoundCues.door("salle_du_trone", "antichambre_trone", "fermer"), "", "la pierre ne claque pas")
	assert_eq(played, [] as Array[String])


func test_guard_bell_only_where_the_data_says() -> void:
	assert_eq(SoundCues.guard_alert("geoles_palais"), "cloche_alerte")
	assert_eq(SoundCues.guard_alert("sentier_falaises"), "")
	assert_false(SoundCues.play(SoundCues.guard_alert("sentier_falaises")))
	assert_eq(played, [] as Array[String])


func test_story_steps_ring_the_bell_and_break_the_seal() -> void:
	var seal := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_04_ouvrir.json"))
	assert_true(seal.contains("\"evenement\":\"son\"") and seal.contains("scelle_ouvre"))
	var siege := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch14_02_plaine.json"))
	assert_true(siege.contains("cloche_alerte"))
	assert_true(SoundCues.play("scelle_ouvre"))
	assert_false(SoundCues.play(""))
	assert_eq(played, ["scelle_ouvre"] as Array[String])


func test_mace_and_spear_have_their_own_sound() -> void:
	var catalog := AudioCatalog.load_default()
	var staging := BattleStaging.shared()
	var battle := BattleCatalog.shared()
	for pair: Array in [["frapper_masse", "coup_masse"], ["frapper_lance", "coup_lance"]]:
		var plan := staging.plan_for(pair[0], battle.technique(pair[0]))
		assert_eq(str(plan["son_impact"]), pair[1], pair[0])
		assert_false(catalog.sound(pair[1]).is_empty())
	var sabre := staging.plan_for("frapper_sabre", battle.technique("frapper_sabre"))
	assert_eq(str(sabre["son_impact"]), "lame", "le sabre garde la lame")


## Sons faits par synthèse (20/12) : chaque déclencheur direct existe dans les données, le son est au catalogue.
func test_synthesised_cues_are_wired_and_in_the_catalog() -> void:
	var catalog := AudioCatalog.load_default()
	for pair: Array in [["ch14_02_plaine", "pont_levis"], ["ch12_01_camp", "banniere_plantee"],
			["ch13_04_chambre", "sort_glace_ou_sceau"]]:
		var steps: Array = DataFile.load_dict("res://data/recit/scenes/%s.json" % pair[0]).get("etapes", [])
		assert_true(steps.has({"evenement": "son", "id": pair[1]}), "%s joue %s" % pair)
		assert_false(catalog.sound(pair[1]).is_empty(), pair[1])


func test_siege_arrows_and_shields_have_their_own_sound() -> void:
	var catalog := AudioCatalog.load_default()
	var staging := BattleStaging.shared()
	var battle := BattleCatalog.shared()
	for pair: Array in [["fleche_fleuve", "fleche_passe"], ["volee_fleuve", "fleche_passe"],
			["lever_bouclier", "coup_bouclier"], ["bouclier_allie", "coup_bouclier"]]:
		var plan := staging.plan_for(pair[0], battle.technique(pair[0]))
		assert_eq(str(plan["son_impact"]), pair[1], pair[0])
		assert_false(catalog.sound(pair[1]).is_empty(), pair[1])
