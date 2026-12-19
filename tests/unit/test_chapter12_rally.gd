extends GutTest
## Le chapitre 12, lot 4b (dossier 11, section 4, « Les quêtes facultatives, qui toutes comptent ») :
## seconde chance des provinces qui ont refusé, peurs cachées non réglées, Koffi et Yao à +40,
## quête personnelle de chaque compagnon et sa technique de fin. Contenu [D] provisoire ; les
## règles sont testées ici.

const START := "res://data/debug_start/chapitre12_rallier.json"
const FINALS := {"tidiane": "dernier_mur", "nafi": "volee_de_fronde",
	"ndeye": "veille_de_la_source", "coumba": "brume_du_lac", "abena": "lame_du_fourneau",
	"ekwalla": "crue_montante", "yande": "racines_du_couvert", "tamo": "charge_du_berger"}


func _flags() -> Dictionary:
	return (DataFile.load_dict(START).get("flags", {}) as Dictionary).duplicate()


func test_second_chance_turns_a_refusal_into_an_oath() -> void:
	var p := ProvinceAllegiance.load_province("collines_de_fer")
	var flags := {"serment.collines_de_fer": "refuse", "serment.collines_de_fer.refus": "poli"}
	assert_true(ProvinceEvents.apply(flags, "seconde_chance", {"province": "collines_de_fer"}))
	assert_true(p.sworn(flags))
	assert_true(flags.has("serment.collines_de_fer.seconde"))
	assert_false(flags.has("serment.collines_de_fer.refus"), "le refus cité disparaît")
	assert_has(p.mattered(flags), "Tu es revenu à Sombé après notre refus, et nous avons prêté serment.")
	assert_false(p.second_chance(flags), "une seule fois")


func test_second_chance_needs_a_refusal() -> void:
	for province in ProvinceAllegiance.ids():
		var p := ProvinceAllegiance.load_province(province)
		var flags := {"serment.%s" % province: "jure"}
		assert_false(p.second_chance(flags), province)
		assert_false(flags.has("serment.%s.seconde" % province))


func test_every_province_has_its_chapter12_acts() -> void:
	for province in ProvinceAllegiance.ids():
		var acts: Array = ProvinceAllegiance.load_province(province).data.actes.map(
			func(a: Dictionary) -> String: return str(a.id))
		assert_has(acts, "seconde_chance", province)
		assert_has(acts, "peur_reglee", province)


func test_settling_a_fear_strengthens_the_unit_once() -> void:
	var p := ProvinceAllegiance.load_province("hautes_savanes")
	var flags := {}
	assert_true(p.settle_fear(flags))
	assert_true(flags.has("peur.hautes_savanes.reglee"))
	assert_true(flags.has("unite.hautes_savanes.renforcee"))
	var after := p.value(flags)
	assert_false(p.settle_fear(flags))
	assert_eq(p.value(flags), after, "compté une seule fois")


func test_koffi_reaches_forty_only_on_the_justice_road() -> void:
	var p := ProvinceAllegiance.load_province("hautes_savanes")
	var justice := {}
	for act in ["tour_de_guet", "fils_potiere", "puits_muet", "la_borgne", "justice",
			"massamba_epargne", "issa_delivre", "koffi_ecoute"]:
		p.apply_act(justice, act)
	assert_gte(p.close_value(justice, "koffi"), 40.0, "justice, tout, écouté : il rejoint")
	var pardon := {}
	for act in ["tour_de_guet", "fils_potiere", "puits_muet", "la_borgne", "pardon",
			"jugement_mere", "issa_delivre", "koffi_ecoute"]:
		p.apply_act(pardon, act)
	assert_lt(p.close_value(pardon, "koffi"), 40.0, "pardon : il ne rejoint pas")
	var pressed := {}
	p.apply_act(pressed, "koffi_presse")
	assert_false(p.apply_act(pressed, "koffi_presse"))


func test_yao_reaches_forty_only_by_buying_the_passage() -> void:
	var p := ProvinceAllegiance.load_province("grand_fleuve")
	var buy := {}
	for act in ["racheter_passage", "gardes_epargnes", "yao_ecoute"]:
		p.apply_act(buy, act)
	assert_eq(p.close_value(buy, "yao"), 40.0)
	var breaking := {}
	for act in ["briser_chaine", "gardes_epargnes", "yao_ecoute"]:
		p.apply_act(breaking, act)
	assert_lt(p.close_value(breaking, "yao"), 40.0)


func test_quests_show_only_where_they_matter() -> void:
	var flags := _flags()
	var shown: Array = Journey.quests(flags).map(func(q: Dictionary) -> String: return q.id)
	for id in ["seconde_savanes", "seconde_collines", "seconde_foret", "peur_savanes",
			"peur_lacs", "peur_collines", "peur_fleuve", "peur_terres", "koffi", "yao"]:
		assert_has(shown, id)
	for id in ["seconde_lacs", "seconde_fleuve", "seconde_terres", "peur_foret"]:
		assert_does_not_have(shown, id, "juré ou réglé : pas de quête")
	for who: String in FINALS:
		assert_has(shown, who, "compagnon recruté")
	flags.erase("acte.collines_de_fer.abena_recrutee")
	shown = Journey.quests(flags).map(func(q: Dictionary) -> String: return q.id)
	assert_does_not_have(shown, "abena", "pas recrutée, pas de quête")
	for q in Journey.quests(flags):
		assert_true(bool(q.facultative) or q.id in ["aya", "awa", "mariam"], q.id)


func test_a_destination_with_several_quests_stays_marked_until_all_are_done() -> void:
	var flags := _flags()
	var kelenga := _destination(flags, "kelenga")
	assert_eq(kelenga.quetes, ["seconde_savanes", "koffi", "nafi"])
	assert_eq(kelenga.quete, "seconde_savanes")
	assert_false(kelenga.faite)
	flags["serment.hautes_savanes.seconde"] = true
	flags["ch12.koffi"] = "faite"
	assert_eq(_destination(flags, "kelenga").quete, "nafi")
	flags["ch12.nafi"] = "faite"
	assert_true(_destination(flags, "kelenga").faite)
	flags.erase("nafi.compagne")
	flags.erase("ch12.nafi")
	assert_eq(_destination(flags, "kelenga").quetes, ["seconde_savanes", "koffi"])


func test_final_techniques_open_with_their_quest() -> void:
	var flags := _flags()
	var locked := Unlocks.locked(flags)
	for who: String in FINALS:
		var tech := str(FINALS[who])
		assert_has(locked, "technique." + tech, tech)
		var data: Dictionary = BattleCatalog.shared().techniques[tech]
		assert_eq(BattleRules.voie_key(data), "technique." + tech)
		assert_has(BattleCatalog.shared().fighters[who].techniques, tech, who)
		var scene := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch12_%s.json" % who))
		assert_true(scene.contains("deblocage." + tech), who)
	assert_has(BattleCatalog.shared().fighters.tidiane_guerrier.techniques, "dernier_mur")


func test_settling_the_highlands_fear_foils_the_second_betrayal() -> void:
	var flags := _flags()
	assert_false(flags.has("seconde_trahison_dejouee"))
	var scene := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch12_peur_terres.json"))
	assert_true(scene.contains("seconde_trahison_dejouee"), "la quête déjoue la trahison du siège")
	flags["seconde_trahison_dejouee"] = true
	var shown: Array = Journey.quests(flags).map(func(q: Dictionary) -> String: return q.id)
	assert_does_not_have(shown, "peur_terres", "déjà déjouée : rien à faire")


func test_prologue_fatou_stays_in_the_prologue() -> void:
	# Bogue : au départ du chapitre 12 (sans recit.prologue_09), Fatou barrait la porte des
	# Veilleuses et le bot restait coincé.
	var flags := _flags()
	for actor in StoryCatalog.actors("portes_veilleuses"):
		if str(actor.id) == "fatou_portes":
			assert_false(StoryScene.holds(str(actor.get("si", "")), flags))


func test_every_new_trigger_is_reachable_from_the_start() -> void:
	var flags := _flags()
	var expected := {"kelenga": ["seconde_savanes", "koffi_ch12", "nafi_ch12", "carte_ch12"],
		"mbanda": ["peur_lacs", "coumba_ch12", "carte_ch12"],
		"sombe": ["seconde_collines", "peur_collines", "abena_ch12", "carte_ch12"],
		"ekok": ["seconde_foret", "yande_ch12", "carte_ch12"],
		"itondo": ["peur_fleuve", "yao_ch12", "ekwalla_ch12", "carte_ch12"],
		"mbehla": ["peur_terres", "tamo_ch12", "carte_ch12"],
		"faubourg_teinturiers": ["issa_ch12"], "portes_veilleuses": ["ndeye_ch12"],
		"cercle_rois": ["tidiane_ch12"]}
	for place: String in expected:
		var live: Array = StoryCatalog.triggers(place).filter(func(t: Dictionary) -> bool:
			return StoryScene.holds(str(t.get("si", "")), flags)).map(
			func(t: Dictionary) -> String: return str(t.id))
		for id: String in expected[place]:
			assert_has(live, id, "%s : %s" % [place, id])
	var mbanda: Array = StoryCatalog.triggers("mbanda").map(func(t: Dictionary) -> String: return t.id)
	assert_has(mbanda, "seconde_lacs")


func test_the_map_keeps_the_list_short() -> void:
	# Bogue vu sur la capture : vingt quêtes débordaient du panneau de la carte.
	var state := GameState.new()
	state.flags = _flags()
	var screen := JourneyScreen.create(state, true)
	add_child_autofree(screen)
	await wait_physics_frames(2)
	screen.choose("kelenga")
	for id in ["aya", "awa", "mariam", "seconde_savanes", "koffi", "nafi"]:
		assert_true(screen.quest_rows.has(id), id)
	assert_false(screen.quest_rows.has("yao"), "une quête d'ailleurs tient dans le résumé")
	assert_lte(screen.quest_rows.size(), 7)
	var summary := screen.find_child("Facultatives", true, false) as Label
	assert_not_null(summary)
	assert_string_contains(summary.text, "faites")


func test_no_entry_is_written_twice() -> void:
	# Bogue : la technique de fin de Nafi portait l'id de la Grêle de pierres de Boué ; le JSON
	# garde la dernière clé en double, et celle de Boué disparaissait sans erreur.
	var indents := {"res://data/battle/techniques.json": 2,
		"res://data/battle/combattants.json": 2, "res://data/recit/deblocages.json": 4}
	for path in indents:
		var re := RegEx.create_from_string("^ {%d}\"([^\"]+)\": \\{" % indents[path])
		var seen := {}
		for line in FileAccess.get_file_as_string(path).split("\n"):
			var m := re.search(line)
			if m == null:
				continue
			assert_false(seen.has(m.get_string(1)), "%s : %s en double" % [path, m.get_string(1)])
			seen[m.get_string(1)] = true
	assert_true(BattleCatalog.shared().techniques.grele_de_pierres.description.contains("Boué"))


func _destination(flags: Dictionary, id: String) -> Dictionary:
	for d in Journey.destinations(flags):
		if d.id == id:
			return d
	return {}
