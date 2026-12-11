extends GutTest
## Chapitre 7, lot 3b (dossier 07, sections 6 et 7) : les trois quêtes d'habitants rendues à la
## forge commune, le forgeron pendu si la cache n'est pas recouverte (Lame fêlée seulement), le
## secret du roi qui ouvre Garde lointaine, le rang de forge de Sombe (2, ou 3 avec le soufflet),
## et les événements d'équipe « objet » et « cauris ».

const P: String = "collines_de_fer"


## Déroule la scène [param id] sur [param flags] (choix [param pick]) ; rend les événements vus,
## les actes et les indices appliqués comme le fait la mise en scène.
func _play(id: String, flags: Dictionary, pick: int = 0) -> Array[Dictionary]:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(id), flags)
	var seen: Array[Dictionary] = []
	var step := runner.start()
	for _guard in 400:
		if runner.finished:
			break
		match runner.current_kind():
			"choix":
				step = runner.choose(pick)
				continue
			"evenement":
				seen.append(step)
				var event := str(step["evenement"])
				if ProvinceEvents.handles(event):
					ProvinceEvents.apply(flags, event, step)
		step = runner.advance()
	return seen


func _events(seen: Array[Dictionary], kind: String) -> Array[Dictionary]:
	return seen.filter(func(e: Dictionary) -> bool: return str(e["evenement"]) == kind)


func _forge_flags() -> Dictionary:
	return {"ch7.etape": "forge", "province.%s" % P: true}


func test_abena_starts_the_three_quests() -> void:
	var flags := {"ch7.etape": "soir"}
	_play("ch7_03_abena", flags)
	assert_eq(flags.get("ch7.seydou"), "commencee")
	assert_eq(flags.get("ch7.main"), "commencee")
	assert_eq(flags.get("ch7.soufflet"), "commence")


func test_the_forge_hands_back_every_quest_found() -> void:
	var flags := _forge_flags()
	flags.merge({"objet.herbe_cendre": true, "objet.soufflet_grave": true, "objet.minerai_cretes": true})
	var seen := _play("ch7_07_forge", flags)
	for act in ["main_brulee", "soufflet", "lame_seydou"]:
		assert_true(flags.has("acte.%s.%s" % [P, act]), act)
	assert_false(flags["objet.herbe_cendre"], "l'herbe est donnée")
	assert_false(flags["objet.soufflet_grave"], "le soufflet est rendu")
	assert_true(flags["objet.lame_seydou"], "la lame finie reste au sac de l'histoire")
	assert_eq(flags["ch7.soufflet"], "rendu")
	assert_eq(_events(seen, "objet").size(), 1, "deux remèdes pour la main brûlée")
	assert_eq(_events(seen, "cauris").size(), 2)
	assert_eq(flags["ch7.choix"], "lame_felee")


func test_nothing_found_means_no_quest_reward() -> void:
	var flags := _forge_flags()
	var seen := _play("ch7_07_forge", flags, 1)
	for act in ["main_brulee", "soufflet", "lame_seydou"]:
		assert_false(flags.has("acte.%s.%s" % [P, act]), act)
	assert_true(_events(seen, "cauris").is_empty())
	assert_eq(flags["ch7.choix"], "fourneau_eteint")


func test_an_uncovered_cache_hangs_a_smith_with_the_cracked_blade() -> void:
	var flags := {"ch7.etape": "nuit", "ch7.choix": "lame_felee"}
	_play("ch7_08_depart", flags)
	assert_true(flags.has("acte.%s.forgeron_pendu" % P))
	assert_true(flags.get("ch7.pendu", false))


func test_a_covered_cache_or_a_dead_furnace_hangs_no_one() -> void:
	for extra: Dictionary in [{"ch7.choix": "lame_felee", "ch7.sabotage": true},
			{"ch7.choix": "fourneau_eteint"}]:
		var flags := {"ch7.etape": "nuit"}
		flags.merge(extra)
		_play("ch7_08_depart", flags)
		assert_false(flags.has("acte.%s.forgeron_pendu" % P), str(extra))


func test_the_plate_teaches_the_far_guard() -> void:
	var flags := {"province.%s" % P: true, "prologue.fini": true}
	assert_has(Unlocks.locked(flags), "technique.garde_lointaine")
	_play("ch7_09_plaque", flags)
	assert_true(flags.get("secret.roi_07", false))
	assert_does_not_have(Unlocks.locked(flags), "technique.garde_lointaine")
	assert_true((DataFile.load_dict("res://data/recit/secrets.json")["secrets"] as Dictionary).has("roi_07"))


func test_the_far_guard_stays_locked_before_the_prologue_ends() -> void:
	assert_has(Unlocks.locked({}), "technique.garde_lointaine")


func test_a_locked_technique_is_refused_and_hidden() -> void:
	var catalog := BattleCatalog.shared()
	var tech := catalog.technique("garde_lointaine")
	assert_eq(BattleRules.voie_key(tech), "technique.garde_lointaine")
	assert_eq(tech.get("arme"), "lance")
	assert_eq(BattleRules.voie_key(catalog.technique("percee")), "", "une technique d'arme est libre")


func test_balance_runs_without_the_kings_secrets() -> void:
	var battle := BattleSim.play(BattleCatalog.shared(), "ch7_colosse", 1)
	assert_has(battle.locked, "technique.garde_lointaine")


func test_the_sombe_forge_goes_higher_with_the_bellows() -> void:
	var plain := _events(_play("ch7_13_forge", {"chapitre7.fini": true}), "forge")
	assert_eq(int(plain[0]["rang"]), 2)
	var bellows := _events(_play("ch7_13_forge", {"chapitre7.fini": true, "ch7.soufflet": "rendu"}), "forge")
	assert_eq(int(bellows[0]["rang"]), 3)


func test_party_events_give_items_and_cauris() -> void:
	var party := PartyState.defaults()
	var before := party.count("remede")
	assert_true(PartyEvents.apply(party, "objet", {"objet": "remede", "quantite": 2}))
	assert_eq(party.count("remede"), before + 2)
	var cauris := party.cauris
	assert_true(PartyEvents.apply(party, "cauris", {"montant": 80}))
	assert_eq(party.cauris, cauris + 80)
	assert_false(PartyEvents.apply(party, "cauris", {"montant": 0}), "rien à donner")
	assert_false(PartyEvents.apply(party, "objet", {"objet": ""}))


func test_the_end_of_chapter_six_hands_the_story_back_to_kame() -> void:
	var triggers := StoryCatalog.shared().triggers("mbanda")
	var hits := triggers.filter(func(t: Dictionary) -> bool: return str(t.get("recit", "")) == "ch7_00_raccord")
	assert_eq(hits.size(), 1, "un foyer de Mbanda mène au chapitre 7")
	var cond := str(hits[0]["si"])
	assert_true(StoryScene.holds(cond, {"chapitre6.fini": true}))
	assert_false(StoryScene.holds(cond, {"chapitre6.fini": true, "ch7.etape": "piste"}), "une seule fois")
	var flags := {"chapitre6.fini": true, "heros": "sika"}
	var runner := StoryRunner.new(StoryCatalog.shared().scene("ch7_00_raccord"), flags)
	var step := runner.start()
	for _guard in 20:
		if StoryScene.kind_of(step) == "lieu" or runner.finished:
			break
		step = runner.advance()
	assert_eq(flags["heros"], "kame")
	assert_eq(flags["ch7.etape"], "piste")
	assert_eq(str(step.get("lieu", "")), "piste_scories")
