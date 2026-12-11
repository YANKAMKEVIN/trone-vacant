extends GutTest
## L'armée du siège (dossier des systèmes v0 ; dossier 11, section 7.1) : chaque source apporte sa
## force, les unités de cœur valent 1, Bakary 3, un frère gagné 2, la seconde trahison −3.


func _all_sworn() -> Dictionary:
	var flags := {}
	for id in ProvinceAllegiance.ids():
		flags["serment.%s" % id] = "jure"
	return flags


func test_nothing_gives_no_force() -> void:
	var flags := {"allegeance.koffi": 0, "allegeance.yao": 0}
	assert_eq(ArmyForce.total(flags), 0)
	assert_eq(ArmyForce.allied_units(flags), [] as Array[Dictionary])


func test_sworn_province_gives_three_favorable_one() -> void:
	var ids := ProvinceAllegiance.ids()
	var flags := {"serment.%s" % ids[0]: "jure", "allegeance.koffi": 0, "allegeance.yao": 0}
	assert_eq(ArmyForce.total(flags), 3)
	var p := ProvinceAllegiance.load_province(ids[1])
	for camp in p.camp_ids():
		flags["allegeance.%s.%s" % [ids[1], camp]] = 25
	assert_eq(ArmyForce.total(flags), 4, "favorable : quelques volontaires")


func test_hostile_province_is_an_enemy_unit() -> void:
	var id := ProvinceAllegiance.ids()[0]
	var flags := {"allegeance.koffi": 0, "allegeance.yao": 0}
	for camp in ProvinceAllegiance.load_province(id).camp_ids():
		flags["allegeance.%s.%s" % [id, camp]] = -60
	assert_eq(ArmyForce.total(flags), 0)
	assert_eq(ArmyForce.enemy_units(flags), 1)


func test_brothers_follow_chapter_13_then_loyalty() -> void:
	assert_eq(ArmyForce.brother_state({}, "koffi"), "essomba", "départ −20")
	assert_eq(ArmyForce.brother_state({"allegeance.koffi": 10}, "koffi"), "ecart")
	assert_eq(ArmyForce.brother_state({"allegeance.koffi": 40}, "koffi"), "rejoint")
	assert_eq(ArmyForce.brother_state({"allegeance.koffi": 60, "ch13.koffi": "ecart"}, "koffi"),
		"ecart", "le choix du chapitre 13 l'emporte")
	var flags := {"ch13.koffi": "rejoint", "ch13.yao": "essomba"}
	assert_eq(ArmyForce.total(flags), 2)
	assert_true(ArmyForce.brother_won(flags))
	assert_eq(ArmyForce.enemy_units(flags), 1)


func test_bakary_and_heart_units() -> void:
	var flags := {"ch13.koffi": "ecart", "ch13.yao": "ecart", "bakary.change_de_camp": true,
		"serment.tidiane": true, "unite.veilleuses": true, "kossa.digue_reparee": true}
	assert_eq(ArmyForce.total(flags), 6)
	var ids: Array = ArmyForce.allied_units(flags).map(func(u: Dictionary) -> String: return u.id)
	assert_eq(ids, ["monts", "veilleuses", "kossa"], "Bakary ne se place pas au conseil")


func test_six_sworn_provinces_reach_eighteen() -> void:
	var flags := _all_sworn()
	flags.merge({"ch13.koffi": "ecart", "ch13.yao": "ecart", "seconde_trahison_dejouee": true})
	assert_eq(ArmyForce.total(flags), 3 * ProvinceAllegiance.ids().size())


func test_betrayal_strikes_only_a_sent_unit() -> void:
	var flags := {"ch13.koffi": "ecart", "ch13.yao": "ecart"}
	assert_false(ArmyForce.betrayed(flags), "pas d'unité, rien à trahir")
	var id := str(ArmyForce.data().trahison.province)
	if not id in ProvinceAllegiance.ids():
		pass_test("Hautes Terres pas encore décrites")
		return
	flags["serment.%s" % id] = "jure"
	assert_true(ArmyForce.betrayed(flags))
	assert_eq(ArmyForce.total(flags), 0, "3 au conseil, −3 sur la plaine")
	assert_eq(ArmyForce.total(flags, false), 3)
	flags["seconde_trahison_dejouee"] = true
	assert_false(ArmyForce.betrayed(flags))
	assert_eq(ArmyForce.total(flags), 3)


func test_every_source_has_words_for_the_council() -> void:
	var flags := _all_sworn()
	flags.merge({"ch13.koffi": "rejoint", "bakary.change_de_camp": true, "unite.veilleuses": true})
	for s in ArmyForce.sources(flags):
		if bool(s.present):
			assert_false(str(s.mots).is_empty(), "%s a ses mots" % s.id)
