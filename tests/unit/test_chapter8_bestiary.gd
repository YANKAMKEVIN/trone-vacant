extends GutTest
## Le bestiaire du chapitre 8 (dossier 08, section 6) : seize rencontres ch8_* de 21 à 29, le Lien
## et l'Étreinte fermés avant le vieux fromager ; Yandé et l'Ombre du couvert (pas de Riposte en
## Pénombre) ; les hommes de Bakary qui fuient à mi-vie ; le bois sacré qui brûle (un fromager par
## tour de table tant qu'un porteur de torche est debout, la Couleuvre au troisième) ; Bakary,
## qu'on tient sans jamais perdre la partie.

const F := preload("res://tests/helpers/battle_fixture.gd")
const ORDER: Array[String] = ["singes", "fourmis", "serpents", "yande", "couvert_traqueurs",
	"couleuvre", "betes_nuit", "calao", "patrouille_ekok", "ravin_poste", "barrage",
	"montee_torches", "montee_archers", "zoa_bois", "zoa_clairiere", "bakary"]
const BEFORE_LINK: Array[String] = ["singes", "fourmis", "serpents", "yande", "couvert_traqueurs"]

var fighters: Dictionary
var encounters: Dictionary
var techniques: Dictionary


func before_all() -> void:
	fighters = DataFile.load_dict("res://data/battle/combattants.json")
	encounters = DataFile.load_dict("res://data/battle/rencontres.json")
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func test_every_encounter_exists_and_names_known_fighters() -> void:
	for id in ORDER:
		var e: Dictionary = encounters.get("ch8_" + id, {})
		assert_false(e.is_empty(), id)
		for entry: Dictionary in e.get("ennemis", []) + e.get("equipe", []):
			assert_true(fighters.has(entry.id), "%s : %s" % [id, entry.id])
		assert_false(JSON.stringify(e).contains("Alma"), "%s : pas d'« Alma » avant le chapitre 11" % id)


func test_levels_go_from_twenty_one_to_twenty_nine() -> void:
	assert_eq(int(encounters.ch8_singes.niveau_equipe), 21)
	assert_eq(int(encounters.ch8_bakary.niveau_equipe), 29)
	for id in ORDER:
		assert_between(int(encounters["ch8_" + id].niveau_equipe), 21, 29, id)
	var progression := DataFile.load_dict("res://data/progression/progression.json")
	assert_eq(int(progression.niveaux_vises.get("8", 0)), 29)


func test_link_and_embrace_open_at_the_old_kapok() -> void:
	for id in ORDER:
		var locks: Array = encounters["ch8_" + id].verrous
		assert_eq(locks.has("voie.lien"), id in BEFORE_LINK, "%s : Lien" % id)
		assert_true(locks.has("voie.foudre"), "%s : la Foudre reste fermée jusqu'au gué" % id)
	assert_eq(String(techniques.etreinte.deblocage), "technique.etreinte")
	assert_true(bool(techniques.etreinte.une_fois_par_combat))
	assert_has(fighters.sika.techniques, "etreinte")
	assert_true(Unlocks.data().systemes.has("technique.etreinte"))


func test_yande_joins_after_her_test() -> void:
	for id in ORDER:
		var team := (encounters["ch8_" + id].equipe as Array).map(func(a: Dictionary) -> String: return a.id)
		assert_eq(team.has("yande"), ORDER.find(id) > ORDER.find("yande"), id)
	assert_eq(fighters.yande.armes, ["dagues"])
	assert_has(fighters.yande.techniques, "ombre_du_couvert")


func test_shadow_of_the_canopy_gives_no_riposte_in_the_gloom() -> void:
	for gloom in [true, false]:
		var c := F.catalog({"heros": F.profile({"armes": ["dagues"], "techniques": ["ombre_du_couvert"]}),
			"ennemi": F.profile({"stats": {"pv": 2000}})}, [{"id": "heros", "arme": "dagues"}], [{"id": "ennemi"}])
		var b := Battle.create(c, "test", 3)
		if gloom:
			b.set_terrain(BattleTerrain.make(ClimateCatalog.shared(), "penombre"))
		b.start()
		var foe := b.find("ennemi")
		foe.energy = 100
		b.status.apply(foe, foe, "riposte", 1.0, [] as Array[Dictionary])
		b.find("heros").energy = 100
		var played := F.act(b, "technique", "heros", "ombre_du_couvert", ["ennemi"])
		assert_ne(played[0]["type"], "refus")
		assert_eq(F.of_type(played, "riposte").is_empty(), gloom, "Pénombre : %s" % gloom)


func test_bakary_men_flee_at_half_health() -> void:
	assert_eq(float(fighters.homme_bakary.reddition), 0.5)
	var b := Battle.create(BattleCatalog.shared(), "ch8_patrouille_ekok", 1)
	b.start()
	var man: Combatant = b.side_of(Combatant.ENEMY).filter(
		func(c: Combatant) -> bool: return c.base_id == "homme_bakary")[0]
	var events: Array[Dictionary] = []
	b.resolver.hurt(man, man.max_hp / 2 + 1, b.find("sika"), events)
	assert_false(man.is_up())
	assert_true(man.surrendered, "il s'en va, il ne meurt pas")


func _fire_battle() -> Battle:
	var c := F.catalog({"heros": F.profile(), "porteur": F.profile(), "autre": F.profile()},
		[{"id": "heros"}], [{"id": "porteur"}, {"id": "autre"}])
	(c.encounters["test"] as Dictionary)["incendie"] = {"tous": 1, "porteurs": "porteur", "arbres": 3, "frappe": 0.25}
	var b := Battle.create(c, "test", 1)
	b.start()
	return b


func _round(b: Battle) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for uid in ["heros", "porteur", "autre"]:
		events.append_array(F.act(b, "defendre", uid))
	return events


func test_a_kapok_catches_fire_each_round_while_a_bearer_stands() -> void:
	var b := _fire_battle()
	var first := _round(b)
	assert_eq(b.tricks.fire.burning, 1)
	assert_eq(F.of_type(first, "scripte").size(), 1)
	_round(b)
	assert_eq(b.find("heros").hp, 200, "deux arbres : la Couleuvre dort encore")
	var third := _round(b)
	assert_true(b.tricks.fire.awoken)
	for uid in ["heros", "porteur", "autre"]:
		assert_eq(b.find(uid).hp, 150, "%s : la Couleuvre frappe tout le monde" % uid)
	assert_eq(F.of_type(third, "scripte").back().id, "couleuvre_reveil")
	_round(b)
	assert_eq(b.find("heros").hp, 150, "une seule fois")


func test_downing_the_bearers_stops_the_fire() -> void:
	var b := _fire_battle()
	_round(b)
	b.resolver.hurt(b.find("porteur"), 999, b.find("heros"), [] as Array[Dictionary])
	for i in 4:
		F.act(b, "defendre", "heros")
		F.act(b, "defendre", "autre")
	assert_eq(b.tricks.fire.burning, 1)
	assert_false(b.tricks.fire.awoken)


func test_only_the_sacred_wood_burns() -> void:
	assert_true(encounters.ch8_zoa_bois.has("incendie"))
	assert_eq(String(encounters.ch8_zoa_bois.incendie.porteurs), "traqueur_torche")
	assert_false(encounters.ch8_zoa_clairiere.has("incendie"))
	var b := Battle.create(BattleCatalog.shared(), "ch8_singes", 1)
	assert_false(b.tricks.fire.is_active())


func test_bakary_is_held_never_a_game_over() -> void:
	var e: Dictionary = encounters.ch8_bakary
	assert_true(bool(e.entrainement), "tomber ne ramène pas à la sauvegarde")
	assert_eq(String(e.tenir_nom), "Tenir")
	assert_true(bool(fighters.bakary.inabattable))
	var held := BattleSim.play(BattleCatalog.shared(), "ch8_bakary", 1)
	assert_true(held.find("bakary").is_up(), "on ne bat pas Bakary")
	var b := Battle.create(BattleCatalog.shared(), "ch8_bakary", 1)
	b.start()
	for c in b.side_of(Combatant.ALLY):
		b.resolver.hurt(c, 99999, b.find("bakary"), [] as Array[Dictionary])
	b._check_end([] as Array[Dictionary])
	assert_eq(b.outcome, "defaite")
	assert_true(b.results()["entrainement"], "l'équipe tombée au premier tour : l'histoire continue")
