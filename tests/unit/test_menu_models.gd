extends GutTest
## Modèles du menu du royaume et de l'écran titre (logique pure, sans écran).


func _state(minutes: float = 18.0) -> GameState:
	var s := GameState.new()
	s.play_time = minutes * 60.0
	return s


func _save(at: int = 1000, now: int = 1000) -> Dictionary:
	return {"last_saved_unix": at, "now_unix": now, "write_status": OK, "can_write": true}


func test_eight_entries_in_bible_order() -> void:
	var m := KingdomMenuModel.build(_state(), "Palais d'Ekondo", _save())
	var ids := []
	for e in m.entries:
		ids.append(e.id)
	assert_eq(ids, ["equipe", "sac", "serments", "carte", "bestiaire", "chroniques", "photo", "reglages"])


func test_bestiary_entry_counts_what_was_seen() -> void:
	var s := _state()
	var m := KingdomMenuModel.build(s, "", _save())
	assert_false(m.entry("bestiaire").ouverte, "s'ouvre après le prologue")
	var total := BestiaryModel.count("", s.bestiary).y
	assert_eq(m.entry("bestiaire").etat, "0 sur %d" % total)
	s.flags["prologue.fini"] = true
	s.bestiary.record_battle({"ennemis": [{"id": "loup_gris", "vaincu": true}]})
	m = KingdomMenuModel.build(s, "", _save())
	assert_true(m.entry("bestiaire").ouverte)
	assert_eq(m.entry("bestiaire").etat, "1 sur %d" % total)


func test_locked_entries_show_their_reason() -> void:
	var m := KingdomMenuModel.build(_state(), "", _save())
	assert_false(m.entry("serments").ouverte)
	assert_eq(m.entry("serments").raison, "s'ouvre avec la 1re province")
	assert_true(m.entry("reglages").ouverte)
	var later := _state()
	later.flags["serments.ouverts"] = true
	assert_true(KingdomMenuModel.build(later, "", _save()).entry("serments").ouverte)


func test_hero_card() -> void:
	var m := KingdomMenuModel.build(_state(78.0), "Palais d'Ekondo", _save(), {"cauris": 40})
	assert_eq(m.hero.nom, "Kamé")
	assert_eq(m.hero.chapitre, "Prologue")
	assert_eq(m.hero.lieu, "Palais d'Ekondo")
	assert_eq(m.hero.temps, "1 h 18")
	assert_eq(m.hero.cauris, 40)


func test_counts_in_status_lines() -> void:
	var m := KingdomMenuModel.build(_state(), "", _save(), {"compagnons": 1, "objets": 12})
	assert_eq(m.entry("equipe").etat, "Kamé · 1 compagnon")
	assert_eq(m.entry("sac").etat, "12 objets")
	assert_eq(KingdomMenuModel.build(_state(), "", _save(), {"objets": 0}).entry("sac").etat, "vide")


func test_counts_come_from_the_party() -> void:
	var s := _state()
	s.party = PartyState.from_dict({"actifs": ["kame", "alma"], "sac": {"baume": 2, "tonique": 1}, "cauris": 25})
	var m := KingdomMenuModel.build(s, "", _save())
	assert_eq(m.entry("equipe").etat, "Kamé · 1 compagnon")
	assert_eq(m.entry("sac").etat, "3 objets")
	assert_eq(m.hero.cauris, 25)


func test_objective_from_story_flag() -> void:
	var s := _state()
	assert_eq(KingdomMenuModel.build(s, "", _save()).objective, "Retrouver Alma avant le tambour du roi")
	s.flags["objectif"] = "Fuir par les jardins"
	assert_eq(KingdomMenuModel.build(s, "", _save()).objective, "Fuir par les jardins")


func test_save_line_never_lies() -> void:
	assert_eq(KingdomMenuModel.build(_state(), "", _save(0, 1000)).save_text, "Pas encore sauvegardé")
	assert_eq(KingdomMenuModel.build(_state(), "", _save(1000, 1030)).save_text, "Sauvegardé à l'instant ✓")
	assert_eq(KingdomMenuModel.build(_state(), "", _save(1000, 1000 + 125)).save_text, "Sauvegardé il y a 2 min ✓")
	assert_eq(KingdomMenuModel.build(_state(), "", _save(1000, 1000 + 7300)).save_text, "Sauvegardé il y a 2 h ✓")
	var failed := _save()
	failed.write_status = ERR_FILE_CANT_WRITE
	var m := KingdomMenuModel.build(_state(), "", failed)
	assert_true(m.save_failed)
	assert_eq(m.save_text, "Sauvegarde impossible, nouvel essai…")
	var locked := _save()
	locked.can_write = false
	assert_true(KingdomMenuModel.build(_state(), "", locked).save_failed)


func test_title_without_game() -> void:
	var t := TitleModel.build(ERR_FILE_NOT_FOUND, GameState.new(), "")
	assert_false(t.can_continue)
	assert_true(t.can_start_new)
	assert_false(t.new_game_needs_confirm)
	assert_eq(t.summary, "Commencer l'histoire")


func test_title_with_game() -> void:
	var t := TitleModel.build(OK, _state(18.0), "Palais d'Ekondo")
	assert_true(t.can_continue)
	assert_eq(t.summary, "Palais d'Ekondo · 0 h 18")
	assert_true(t.new_game_needs_confirm, "effacer une partie demande deux touchers")


func test_protected_games_are_never_offered_for_erasure() -> void:
	for status in [ERR_INVALID_DATA, ERR_FILE_CORRUPT]:
		var t := TitleModel.build(status, GameState.new(), "")
		assert_false(t.can_continue)
		assert_false(t.can_start_new, "partie gardée intacte (%s)" % error_string(status))
		assert_false(t.notice.is_empty())


func test_double_touch_confirmation() -> void:
	var c := TitleModel.Confirm.new()
	c.window_s = 3.0
	assert_true(c.touch(0.0, false), "sans partie : un toucher suffit")
	assert_false(c.touch(1.0, true), "premier toucher : avertissement")
	assert_true(c.is_armed(2.0))
	assert_true(c.touch(2.5, true), "second toucher dans le délai : confirmé")
	assert_false(c.touch(10.0, true))
	assert_false(c.touch(14.0, true), "trop tard : on réarme")
	assert_true(c.touch(15.0, true))


func test_the_hero_card_does_not_claim_an_unearned_or_reunited_half_key() -> void:
	var state:=_state()
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.objet_histoire),"")
	state.flags["objet.demi_cle_aube"]=true
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.objet_histoire),"Demi-clé de l'Aube, au cou")
	state.flags["alma.nommee"]=true
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.objet_histoire),"Clé de l'Aube, portée par Alma")
	state.flags["ch11.etape"]="cle"
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.objet_histoire),"Clé de l'Aube, dans l'eau du gué")
	state.flags["ch11.etape"]="kouassi"
	state.party.chief="sika"
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.objet_histoire),"La clé réunie, au cou")


func test_the_relic_status_changes_language_without_changing_the_save() -> void:
	var state:=_state()
	state.flags={"objet.demi_cle_aube":true,"alma.nommee":true}
	var before:=state.flags.duplicate(true)
	I18n.set_language("en")
	var english:=KingdomMenuModel.build(state,"",_save())
	I18n.set_language("fr")
	assert_eq(str(english.hero.objet_histoire),"Key of the Dawn, worn by Alma")
	assert_eq(state.flags,before)
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.objet_histoire),"Clé de l'Aube, portée par Alma")


func test_kames_menu_portrait_grows_at_his_own_seven_year_leap() -> void:
	var state:=_state()
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.portrait),"res://assets/ui/portraits/kame.webp")
	state.flags["chapitre1.fini"]=true
	var adult:=str(KingdomMenuModel.build(state,"",_save()).hero.portrait)
	assert_eq(adult,"res://data/ui/portraits/kame_adulte.tres")
	assert_true(ResourceLoader.exists(adult),"le portrait adulte est déjà livré")
	state.flags.erase("chapitre1.fini")
	assert_eq(str(KingdomMenuModel.build(state,"",_save()).hero.portrait),"res://assets/ui/portraits/kame.webp")
