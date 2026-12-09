extends GutTest
## Modèles du Sac et de l'Équipe (logique pure) : onglets, fiche, utilisation hors combat,
## objets de l'histoire, toucher puis toucher.


func _party(data: Dictionary) -> PartyState:
	return PartyState.from_dict(data)


func test_rows_are_sorted_by_tab() -> void:
	var p := _party({"sac": {"tonique": 2, "baume": 3, "grand_baume": 1, "inconnu": 1}})
	var ids := BagModel.rows(p, {}, "soins").map(func(r: Dictionary) -> String: return r.id)
	assert_eq(ids, ["baume", "grand_baume"])
	assert_eq(BagModel.rows(p, {}, "combat")[0].quantite, 2)
	assert_eq(BagModel.rows(p, {}, "tresor")[0].id, "inconnu", "un objet sans fiche reste visible")


func test_story_items_come_from_flags() -> void:
	var flags := {"objet.demi_cle_aube": true, "objet.perdu": false, "autre": true}
	assert_eq(BagModel.story_items(flags), ["demi_cle_aube"] as Array[String])
	var rows := BagModel.rows(PartyState.defaults(), flags, "histoire")
	assert_eq(rows.size(), 1)
	assert_eq(rows[0].nom, "Demi-clé de l'Aube")
	assert_false(BagModel.discardable("demi_cle_aube"), "un objet de l'histoire ne se jette pas")
	assert_eq(BagModel.total(PartyState.defaults(), flags), 4)


func test_effect_texts() -> void:
	assert_eq(BagModel.effect_text("baume"), "Rend 60 PV à un allié.")
	assert_eq(BagModel.effect_text("baume_partage"), "Rend 60 PV à toute l'équipe.")
	assert_eq(BagModel.effect_text("sel_de_reveil"), "Relève un allié tombé avec 25 % de ses PV.")
	assert_eq(BagModel.effect_text("tonique"), "Rend 30 d'Énergie à un allié.")
	assert_eq(BagModel.effect_text("demi_cle_aube"), "")


func test_heal_one_member() -> void:
	var p := _party({"actifs": ["kame", "alma"], "membres": {"kame": {"pv": 100}}, "sac": {"baume": 2}})
	var r := BagModel.use(p, "baume", "kame")
	assert_true(r.ok)
	assert_eq(r.soins, {"kame": 60})
	assert_eq(TeamModel.pv(p, "kame"), 160)
	assert_eq(p.count("baume"), 1)
	assert_string_contains(str(r.message), "Kamé")


func test_heal_caps_at_max_and_clears_pv() -> void:
	var p := _party({"membres": {"kame": {"pv": TeamModel.max_pv("kame") - 10}}, "sac": {"baume": 1}})
	assert_eq(BagModel.use(p, "baume", "kame").soins, {"kame": 10})
	assert_null(p.member_value("kame", "pv"), "PV pleins = valeur absente")


func test_full_health_keeps_the_item() -> void:
	var p := _party({"sac": {"baume": 1}})
	var r := BagModel.use(p, "baume", "kame")
	assert_false(r.ok)
	assert_eq(p.count("baume"), 1)
	assert_eq(r.message, "Kamé est en pleine forme.")


func test_heal_everyone() -> void:
	var p := _party({"actifs": ["kame", "alma"], "membres": {"kame": {"pv": 200}, "alma": {"pv": 50}},
		"sac": {"baume_partage": 1}})
	var r := BagModel.use(p, "baume_partage", "")
	assert_eq(r.soins, {"kame": 30, "alma": 60})
	assert_eq(p.count("baume_partage"), 0)


func test_battle_only_items_are_not_used_here() -> void:
	var p := _party({"sac": {"tonique": 1, "sel_de_reveil": 1}})
	assert_false(BagModel.usable_outside("tonique"))
	assert_false(BagModel.usable_outside("sel_de_reveil"))
	assert_false(BagModel.use(p, "tonique", "kame").ok)
	assert_eq(p.count("tonique"), 1)


func test_discard() -> void:
	var p := _party({"sac": {"tonique": 2}})
	assert_true(BagModel.discard(p, "tonique"))
	assert_eq(p.count("tonique"), 1)
	assert_false(BagModel.discard(p, "demi_cle_aube"))


func test_cards_and_sheet() -> void:
	var p := _party({"actifs": ["kame", "alma"], "membres": {"kame": {"pv": 99, "posture": "garde"}}})
	var kame := TeamModel.card(p, "kame")
	assert_eq(kame.pv, 99)
	assert_eq(kame.ligne, "Lance · Garde")
	assert_true(kame.portrait.ends_with("kame.webp"))
	var alma := TeamModel.card(p, "alma")
	assert_string_contains(str(alma.ligne), "voies")
	var sheet := TeamModel.sheet(p, "alma").map(func(l: Array) -> String: return l[0])
	assert_has(sheet, "Voies")
	assert_does_not_have(sheet, "Posture", "seul Kamé porte une posture")
	assert_has(TeamModel.sheet(p, "kame").map(func(l: Array) -> String: return l[0]), "Imprégnation")


func test_picker_swaps_and_moves() -> void:
	var p := _party({"actifs": ["kame", "alma"], "reserve": ["sika"]})
	var picker := TeamModel.Picker.new(p)
	assert_eq(picker.touch("actifs", "").action, "rien")
	assert_eq(picker.touch("actifs", "alma").action, "choisir")
	assert_eq(picker.touch("actifs", "alma").action, "lacher")
	picker.touch("reserve", "sika")
	assert_eq(picker.touch("actifs", "alma").action, "echanger")
	assert_eq(p.active, ["kame", "sika"] as Array[String])
	picker.touch("reserve", "alma")
	assert_eq(picker.touch("actifs", "").action, "en_combat")
	assert_eq(p.active, ["kame", "sika", "alma"] as Array[String])
	picker.touch("actifs", "sika")
	assert_eq(picker.touch("reserve", "").action, "en_reserve")
	assert_eq(p.reserve, ["sika"] as Array[String])


func test_picker_refusals() -> void:
	var p := _party({"actifs": ["kame"], "reserve": ["alma"]})
	var picker := TeamModel.Picker.new(p)
	picker.touch("actifs", "kame")
	var r := picker.touch("reserve", "alma")
	assert_eq(r.action, "refus")
	assert_eq(r.message, "Kamé reste toujours en combat.")
	picker.touch("actifs", "kame")
	assert_eq(picker.touch("reserve", "").action, "refus")
	assert_eq(p.active, ["kame"] as Array[String], "rien n'a bougé")
