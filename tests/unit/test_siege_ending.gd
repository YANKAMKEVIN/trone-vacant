extends GutTest
## Les trois fins et l'être cher (dossier 11, sections 7.2 et 8 ; décisions de Kevin du 9
## décembre) : chaque seuil, chaque égalité, et la fin écrite une seule fois.


func test_thresholds() -> void:
	assert_eq(SiegeEnding.issue_for(18, true), "couronnement")
	assert_eq(SiegeEnding.issue_for(25, true), "couronnement")
	assert_eq(SiegeEnding.issue_for(18, false), "prix_fort", "18 sans frère gagné")
	assert_eq(SiegeEnding.issue_for(17, true), "prix_fort")
	assert_eq(SiegeEnding.issue_for(10, false), "prix_fort")
	assert_eq(SiegeEnding.issue_for(9, true), "exil")
	assert_eq(SiegeEnding.issue_for(0, false), "exil")
	assert_eq(SiegeEnding.issue_for(-3, false), "exil")


func test_dear_one_is_the_lowest_loyalty() -> void:
	var members := ["kame", "sika", "tidiane", "ndeye", "nafi"]
	var flags := {"allegeance.tidiane": 50, "allegeance.ndeye": 12}
	assert_eq(SiegeEnding.dear_one(flags, members), "ndeye")
	flags["allegeance.nafi"] = 5
	assert_eq(SiegeEnding.dear_one(flags, members), "nafi")


func test_tie_goes_to_who_joined_first() -> void:
	var members := ["kame", "nafi", "ndeye", "tidiane"]
	assert_eq(SiegeEnding.dear_one({}, members), "tidiane", "tous à +30 : Tidiane, le premier")
	assert_eq(SiegeEnding.dear_one({"allegeance.tidiane": 40}, members), "ndeye")


func test_twins_and_bakary_never_fall() -> void:
	var flags := {"allegeance.kame": -90, "allegeance.sika": -90, "allegeance.bakary": -90}
	assert_eq(SiegeEnding.dear_one(flags, ["kame", "sika", "bakary"]), "")
	assert_eq(SiegeEnding.dear_one(flags, ["kame", "sika", "bakary", "abena"]), "abena")


func test_a_rallied_brother_can_be_the_dear_one() -> void:
	var flags := {"ch13.yao": "rejoint", "allegeance.yao": 41}
	assert_eq(SiegeEnding.dear_one(flags, ["kame", "tidiane"]), "tidiane", "41 > 30")
	flags["allegeance.yao"] = 20
	assert_eq(SiegeEnding.dear_one(flags, ["kame", "tidiane"]), "yao")


func test_write_once() -> void:
	var flags := {"ch13.koffi": "ecart", "ch13.yao": "ecart", "allegeance.ndeye": 10}
	var changes := SiegeEnding.write_once(flags, ["kame", "ndeye", "tidiane"])
	assert_eq(str(flags["fin.issue"]), "exil")
	assert_eq(str(flags["fin.etre_cher"]), "", "on ne meurt que dans le prix fort")
	assert_eq(str(flags["fin.etre_cher_blesse"]), "ndeye")
	assert_eq(changes["fin.force"], 0)
	for id in ProvinceAllegiance.ids():
		flags["serment.%s" % id] = "jure"
	assert_eq(SiegeEnding.write_once(flags, ["kame"]), {}, "un rechargement ne change rien")
	assert_eq(str(flags["fin.issue"]), "exil")


func test_prix_fort_names_who_falls() -> void:
	var flags := {"ch13.koffi": "ecart", "ch13.yao": "ecart", "allegeance.abena": 3,
		"seconde_trahison_dejouee": true}
	var ids := ProvinceAllegiance.ids()
	for i in 4:
		flags["serment.%s" % ids[i]] = "jure"
	SiegeEnding.write_once(flags, ["kame", "sika", "abena", "tidiane"])
	assert_eq(str(flags["fin.issue"]), "prix_fort")
	assert_eq(str(flags["fin.etre_cher"]), "abena")
	assert_eq(str(flags["fin.etre_cher_blesse"]), "")


func test_coronation_needs_a_brother() -> void:
	var flags := {"ch13.koffi": "rejoint", "ch13.yao": "ecart", "bakary.change_de_camp": true,
		"seconde_trahison_dejouee": true, "serment.tidiane": true, "unite.veilleuses": true,
		"kossa.digue_reparee": true}
	for id in ProvinceAllegiance.ids().slice(0, 4):
		flags["serment.%s" % id] = "jure"
	assert_eq(SiegeEnding.compute(flags, []).force, 20)
	assert_eq(SiegeEnding.compute(flags, []).issue, "couronnement")
	flags["ch13.koffi"] = "ecart"
	assert_eq(SiegeEnding.compute(flags, []).issue, "prix_fort", "18 sans frère")


func test_data_is_sound() -> void:
	assert_eq(SiegeEnding.problems(), [] as Array[String])


func test_team_ids_read_the_companion_loyalty() -> void:
	var members := ["kame", "tidiane_guerrier", "nafi"]
	assert_eq(SiegeEnding.dear_one({}, members), "tidiane_guerrier", "Tidiane rallié le premier")
	assert_eq(SiegeEnding.dear_one({"allegeance.tidiane": 60}, members), "nafi")


func test_a_rallied_brother_is_at_least_at_the_threshold() -> void:
	# Bug du bot : Koffi rallié sans drapeau de loyauté comptait −20 et devenait l'être cher.
	var flags := {"ch13.koffi": "rejoint", "allegeance.ndeye": 17}
	assert_eq(SiegeEnding.loyalty(flags, "koffi"), 40.0)
	assert_eq(SiegeEnding.dear_one(flags, ["kame", "ndeye", "nafi"]), "ndeye")
	assert_eq(SiegeEnding.loyalty({"ch13.yao": "ecart"}, "yao"), -20.0)


func test_the_rallied_bakary_never_falls() -> void:
	# Bakary rallié est dans l'équipe sous « bakary_allie » (profil d'allié, pas l'ennemi inabattable).
	assert_eq(SiegeEnding.dear_one({"allegeance.ndeye": 50}, ["kame", "bakary_allie", "ndeye"]), "ndeye")
