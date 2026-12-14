extends GutTest
## Bestiaire : faits gardés par la partie ([BestiaryLog]), paliers et pages ([BestiaryModel]),
## reprise des anciennes parties ([BestiaryBackfill]) et cohérence des données.

var catalog: BattleCatalog


func before_all() -> void:
	catalog = BattleCatalog.shared()


func _won(ids: Array, weak: Dictionary = {}) -> Dictionary:
	var enemies := []
	for id: String in ids:
		enemies.append({"id": id, "vaincu": true})
	return {"resultat": "victoire", "ennemis": enemies, "bestiaire": weak}


func test_a_battle_counts_each_profile_once_seen_and_each_body_beaten() -> void:
	var log := BestiaryLog.new()
	log.record_battle(_won(["loup_gris", "loup_gris", "eclaireur_lance"]))
	assert_eq(log.seen("loup_gris"), 1, "un combat = vu une fois")
	assert_eq(log.beaten("loup_gris"), 2, "deux loups tombés")
	assert_eq(log.beaten("eclaireur_lance"), 1)
	log.record_battle({"resultat": "defaite", "ennemis": [{"id": "loup_gris", "vaincu": false}]})
	assert_eq(log.seen("loup_gris"), 2)
	assert_eq(log.beaten("loup_gris"), 2, "une défaite ne fait vaincre personne")


func test_revealed_weaknesses_stay_and_feed_the_next_battle() -> void:
	var log := BestiaryLog.new()
	log.record_battle(_won(["loup_gris"], {"loup_gris": ["feu"], "jamais_vu": ["eau"]}))
	assert_eq(log.weaknesses(), {"loup_gris": ["feu"]}, "seulement les profils vus")
	log.record_battle(_won(["loup_gris"], {"loup_gris": ["feu"]}))
	assert_eq(log.fights.loup_gris.faiblesses, ["feu"], "sans doublon")


func test_log_survives_a_save_round_trip_and_ignores_garbage() -> void:
	var log := BestiaryLog.new()
	log.record_battle(_won(["hyene"], {"hyene": ["feu"]}))
	log.note_fauna("belier")
	var back := BestiaryLog.from_dict(JSON.parse_string(JSON.stringify(log.to_dict())))
	assert_eq(back.to_dict(), log.to_dict())
	var odd := BestiaryLog.from_dict({"combat": {"a": {"vus": 1, "vaincus": 9, "faiblesses": ["feu", 3, "feu"]},
		"b": {"vus": 0}, "": {"vus": 2}, "c": "x"}, "faune": {"belier": true, "x": 1}})
	assert_eq(odd.fights.keys(), ["a"])
	assert_eq(odd.beaten("a"), 9, "plusieurs corps vaincus en un combat")
	assert_eq(odd.fights.a.faiblesses, ["feu"])
	assert_eq(odd.fauna.keys(), ["belier"])
	assert_eq(BestiaryLog.from_dict("rien").to_dict(), {"combat": {}, "faune": {}})


func test_fauna_is_noted_once() -> void:
	var log := BestiaryLog.new()
	assert_true(log.note_fauna("aigle"))
	assert_false(log.note_fauna("aigle"))
	assert_false(log.note_fauna(""))


func test_tiers_unlock_step_by_step() -> void:
	var log := BestiaryLog.new()
	var wolf := BestiaryModel.entry("loup_gris")
	assert_eq(BestiaryModel.tier(wolf, log), "inconnu")
	var p := BestiaryModel.page("loup_gris", log, catalog)
	assert_eq(p.nom, "", "rien ne fuit d'une entrée jamais vue")
	assert_eq(p.lore, "")
	assert_eq(p.portrait != "", true, "le portrait reste connu de l'écran, qui ne le montre pas")
	log.record_battle({"resultat": "defaite", "ennemis": [{"id": "loup_gris", "vaincu": false}]})
	p = BestiaryModel.page("loup_gris", log, catalog)
	assert_eq(p.palier, "vu")
	assert_eq(p.nom, "Loup gris")
	assert_eq(p.regions, ["Les Monts Voilés"])
	assert_eq(p.lore, "", "le lore attend une victoire")
	assert_eq(p.verrou, BestiaryModel.text("verrou_histoire"))
	log.record_battle(_won(["loup_gris"]))
	p = BestiaryModel.page("loup_gris", log, catalog)
	assert_eq(p.palier, "connu")
	assert_ne(p.lore, "")
	assert_true(p.stats.is_empty(), "les chiffres attendent trois victoires")
	assert_string_contains(p.verrou, "(1 sur 3)")
	log.record_battle(_won(["loup_gris", "loup_gris"]))
	p = BestiaryModel.page("loup_gris", log, catalog)
	assert_eq(p.palier, "etudie")
	assert_eq(p.verrou, "")
	assert_eq(p.niveau, int(catalog.fighters.loup_gris.niveau))
	assert_eq((p.stats as Array).map(func(s: Dictionary) -> String: return s.id),
		["pv", "force", "esprit", "defense", "vitesse"])
	assert_false((p.techniques as Array).is_empty())


func test_weaknesses_show_only_once_revealed() -> void:
	var log := BestiaryLog.new()
	log.record_battle(_won(["loup_gris"]))
	var p := BestiaryModel.page("loup_gris", log, catalog)
	assert_true((p.faiblesses as Array).is_empty())
	assert_eq(p.faiblesses_texte, BestiaryModel.text("faiblesse_a_trouver"))
	log.learn("loup_gris", ["feu"])
	p = BestiaryModel.page("loup_gris", log, catalog)
	assert_eq((p.faiblesses as Array).map(func(w: Dictionary) -> String: return w.id), ["feu"])
	assert_eq(p.faiblesses_texte, "", "tout est su")


func test_grouped_entry_shows_the_strongest_profile_met() -> void:
	var log := BestiaryLog.new()
	log.record_battle(_won(["soldat_lance", "soldat_lance", "soldat_lance"]))
	var e := BestiaryModel.entry("soldat_lance")
	assert_eq(BestiaryModel.shown_profile(e, log, catalog), "soldat_lance")
	log.record_battle(_won(["soldat_siege"]))
	assert_eq(BestiaryModel.shown_profile(e, log, catalog), "soldat_siege")
	assert_eq(BestiaryModel.page("soldat_lance", log, catalog).niveau,
		int(catalog.fighters.soldat_siege.niveau))


func test_fauna_is_known_once_sighted_and_never_shows_fight_data() -> void:
	var log := BestiaryLog.new()
	assert_eq(BestiaryModel.page("faune_belier", log, catalog).palier, "inconnu")
	log.note_fauna("belier")
	var p := BestiaryModel.page("faune_belier", log, catalog)
	assert_eq(p.palier, "connu")
	assert_true(p.faune)
	assert_ne(p.lore, "")
	assert_true((p.stats as Array).is_empty() and (p.faiblesses as Array).is_empty())
	assert_eq(BestiaryModel.page("loup_gris", log, catalog).palier, "inconnu",
		"la faune n'ouvre pas la bête du combat")


func test_counts_and_rows() -> void:
	var log := BestiaryLog.new()
	var total := BestiaryModel.count("", log).y
	assert_eq(total, BestiaryModel.entries().size())
	log.record_battle(_won(["hyene"]))
	log.note_fauna("aigle")
	assert_eq(BestiaryModel.count("", log).x, 2)
	assert_eq(BestiaryModel.count("betes", log), Vector2i(1, BestiaryModel.rows("betes", log, catalog).size()))
	var rows := BestiaryModel.rows("betes", log, catalog)
	var hyena: Array = rows.filter(func(r: Dictionary) -> bool: return r.id == "hyene")
	assert_eq(hyena[0].nom, "Hyène de la savane")
	var unknown: Array = rows.filter(func(r: Dictionary) -> bool: return r.palier == "inconnu")
	assert_true(unknown.all(func(r: Dictionary) -> bool: return r.nom == ""))


func test_backfill_reads_won_and_lost_groups() -> void:
	var groups := BestiaryBackfill.group_encounters()
	assert_true(groups.has("enclos_est"), "les groupes des lieux sont lus")
	var log := BestiaryBackfill.from_flags({"issue.enclos_est": "victoire", "combat.enclos_est": true})
	assert_gt(log.beaten("lycaon_neiges"), 0, "les lycaons des bergeries sont vaincus")
	var lost := BestiaryBackfill.from_flags({"issue.enclos_est": "defaite"})
	assert_eq(lost.seen("lycaon_neiges"), 1)
	assert_eq(lost.beaten("lycaon_neiges"), 0)
	assert_true(BestiaryBackfill.from_flags({}).fights.is_empty())


func test_save_v7_to_v8_backfills_and_keeps_an_existing_bestiary() -> void:
	var m := SaveMigrations.new()
	var moved := m.step(7, {"place": "x", "flags": {"issue.enclos_est": "victoire"}})
	assert_gt(BestiaryLog.from_dict(moved.bestiaire).beaten("lycaon_neiges"), 0)
	var kept := m.step(7, {"bestiaire": {"combat": {"hyene": {"vus": 4, "vaincus": 4}}}})
	assert_eq(kept.bestiaire.combat.hyene.vus, 4)
	assert_eq(m.step(7, {"place": "x"}).bestiaire, {"combat": {}, "faune": {}}, "sans drapeaux")


## Données : chaque ennemi posé dans un lieu a son entrée ou est exclu ; profils, régions,
## portraits et modèles existent ; chaque entrée a sa ligne de lore.
func test_every_placed_enemy_has_an_entry_or_is_excluded() -> void:
	var covered := {}
	for e: Dictionary in BestiaryModel.entries():
		for id: Variant in e.get("profils", []):
			assert_false(covered.has(id), "%s dans deux entrées" % id)
			covered[id] = true
	for id: Variant in BestiaryModel.excluded():
		assert_false(covered.has(id), "%s exclu et pourtant dans une entrée" % id)
		covered[id] = true
	var groups := BestiaryBackfill.group_encounters()
	for group: String in groups:
		for encounter: String in groups[group]:
			for enemy: Dictionary in (catalog.encounters.get(encounter, {}) as Dictionary).get("ennemis", []):
				assert_true(covered.has(enemy.id), "%s (%s) sans entrée du bestiaire" % [enemy.id, encounter])


func test_entries_are_well_formed() -> void:
	var regions: Dictionary = Journey.map_data().get("regions", {})
	var categories := BestiaryModel.tabs().map(func(t: Dictionary) -> String: return t.id)
	var ids := {}
	for e: Dictionary in BestiaryModel.entries():
		assert_false(ids.has(e.id), "id unique : %s" % e.id)
		ids[e.id] = true
		assert_has(categories, e.categorie, e.id)
		assert_ne(str(e.get("lore", "")), "", "lore de %s" % e.id)
		assert_false((e.get("regions", []) as Array).is_empty(), "régions de %s" % e.id)
		for r: Variant in e.regions:
			assert_true(regions.has(r), "%s : région %s" % [e.id, r])
		for id: Variant in e.get("profils", []):
			assert_true(catalog.fighters.has(id), "%s : profil %s" % [e.id, id])
		assert_eq(e.has("faune"), e.categorie == "faune", e.id)
		assert_true(e.has("faune") or not (e.get("profils", []) as Array).is_empty(), e.id)
		assert_true(ResourceLoader.exists(BestiaryModel.portrait(e, catalog)), "portrait de %s" % e.id)
		var figure := BestiaryModel.figure(e, catalog)
		assert_true(CharacterModel.has_model(figure) or ResourceLoader.exists(BestiaryModel.portrait(e, catalog)),
			"%s : un corps ou un portrait" % e.id)


func test_fauna_entries_name_real_species_with_a_body() -> void:
	var species: Dictionary = DataFile.load_dict("res://data/monde/faune.json").get("especes", {})
	for e: Dictionary in BestiaryModel.entries():
		if e.has("faune"):
			assert_true(species.has(e.faune), "%s : espèce %s" % [e.id, e.faune])
			assert_has(["bete", "vol"], str((species.get(e.faune, {}) as Dictionary).get("genre", "")), e.id)
			assert_true(CharacterModel.has_model(str(e.figure)), "%s : modèle" % e.id)
