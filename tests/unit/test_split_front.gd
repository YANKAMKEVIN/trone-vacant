extends GutTest
## Le front divisé de la brèche et les événements du siège (dossier 11, section 6.3) : Kamé et
## deux compagnons, puis Alma et deux autres (Bakary en plus s'il est rallié), la rejonction, la
## fin écrite une fois, l'être cher qui tombe, et son nom dans les répliques.


func _state() -> GameState:
	var state := GameState.new()
	state.party = PartyState.from_dict({"chef": "kame",
		"actifs": ["kame", "sika", "tidiane_guerrier", "nafi"],
		"reserve": ["abena", "ndeye", "awa"],
		"membres": {"kame": {}, "sika": {}, "tidiane_guerrier": {}, "nafi": {}, "abena": {},
			"ndeye": {}, "awa": {}}})
	state.flags = {"equipe.commune": true, "alma.nommee": true}
	return state


func test_kame_front_then_alma_front_then_rejoin() -> void:
	var s := _state()
	assert_true(SplitFront.split(s.party, s.flags, "kame", 2))
	assert_eq(s.party.active, ["kame", "tidiane_guerrier", "nafi"] as Array[String])
	assert_eq(s.party.chief, "kame")
	assert_true(SplitFront.split(s.party, s.flags, "sika", 2))
	assert_eq(s.party.active, ["sika", "abena", "ndeye"] as Array[String], "les suivants")
	assert_eq(s.party.chief, "sika", "Alma mène son front")
	assert_false(HeroSwitch.sync(s), "le front n'est pas défait par l'équipe commune")
	assert_true(SplitFront.rejoin(s.party, s.flags))
	assert_eq(s.party.active, ["kame", "sika", "tidiane_guerrier", "nafi"] as Array[String])
	assert_eq(s.party.chief, "kame")
	assert_false(s.flags.has(SplitFront.FLAG))


func test_bakary_joins_alma_front() -> void:
	var s := _state()
	s.party.add_member("bakary_allie")
	SplitFront.split(s.party, s.flags, "kame", 2)
	assert_false(s.party.active.has("bakary_allie"), "Bakary garde la porte d'Alma")
	SplitFront.split(s.party, s.flags, "sika", 2, ["bakary_allie"])
	assert_eq(s.party.active, ["sika", "abena", "ndeye", "bakary_allie"] as Array[String])


func test_duel_alone() -> void:
	var s := _state()
	SplitFront.split(s.party, s.flags, "kame", 0)
	assert_eq(s.party.active, ["kame"] as Array[String])
	SplitFront.rejoin(s.party, s.flags)
	assert_eq(s.party.active.size(), 4)


func test_rejoin_skips_who_left() -> void:
	var s := _state()
	SplitFront.split(s.party, s.flags, "kame", 2)
	s.flags["fin.etre_cher"] = "nafi"
	assert_true(ArmyEvents.apply(s, "tombe", {}))
	assert_true(s.flags.get("mort.nafi", false))
	SplitFront.rejoin(s.party, s.flags)
	assert_eq(s.party.active, ["kame", "sika", "tidiane_guerrier"] as Array[String])
	assert_false(s.party.has_member("nafi"))


func test_the_twins_never_fall() -> void:
	var s := _state()
	s.flags["fin.etre_cher"] = "kame"
	assert_false(ArmyEvents.apply(s, "tombe", {}))
	s.flags["fin.etre_cher"] = ""
	assert_false(ArmyEvents.apply(s, "tombe", {}))


func test_ending_event_writes_once() -> void:
	var s := _state()
	s.flags.merge({"ch13.koffi": "ecart", "ch13.yao": "ecart"})
	assert_true(ArmyEvents.apply(s, "fin", {}))
	assert_eq(str(s.flags["fin.issue"]), "exil")
	assert_false(ArmyEvents.apply(s, "fin", {}), "déjà écrite")


func test_lines_name_the_dear_one() -> void:
	var flags := {"fin.etre_cher": "tidiane_guerrier"}
	var catalog := StoryCatalog.shared()
	var name := func(id: String) -> String: return StoryText.person(id, catalog)
	assert_eq(StoryText.fill("{nom:fin.etre_cher} tombe.", flags, name), "Tidiane tombe.")
	assert_eq(StoryText.fill("{nom:fin.vide} reste.", flags, name), "quelqu'un reste.")
	assert_eq(StoryText.fill("Rien à remplacer.", flags, name), "Rien à remplacer.")
