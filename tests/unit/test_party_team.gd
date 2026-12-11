extends GutTest
## L'équipe de la partie dans un combat de l'histoire ([PartyTeam], `equipe_partie`) : les
## actifs et les remplaçants du joueur avec leurs réglages, les obligatoires toujours actifs,
## l'équipe écrite pour la simulation et pour les rencontres ordinaires.

const ENCOUNTER := {"equipe_partie": true, "obligatoires": ["kame", "sika"],
	"equipe": [{"id": "kame", "arme": "lance", "impregnation": "souffle_du_roi"}, {"id": "sika"},
		{"id": "tidiane_guerrier"}, {"id": "nafi"}]}


func _party(active: Array, reserve: Array) -> PartyState:
	var members := {}
	for id: String in active + reserve:
		members[id] = {}
	members["kame"] = {"arme": "sabre", "posture": "garde", "impregnation": "vent"}
	return PartyState.from_dict({"chef": "kame", "actifs": active, "reserve": reserve, "membres": members})


func _ids(entries: Array[Dictionary]) -> Array:
	return entries.map(func(e: Dictionary) -> String: return String(e.id))


func test_written_team_without_party_or_flag() -> void:
	assert_eq(_ids(PartyTeam.entries(null, ENCOUNTER)), ["kame", "sika", "tidiane_guerrier", "nafi"])
	var plain := ENCOUNTER.duplicate()
	plain.erase("equipe_partie")
	var party := _party(["kame", "awa"], [])
	assert_eq(_ids(PartyTeam.entries(party, plain)), ["kame", "sika", "tidiane_guerrier", "nafi"])


func test_party_actives_then_reserve_with_their_settings() -> void:
	var party := _party(["kame", "sika", "nafi", "awa"], ["abena", "ndeye"])
	var team := PartyTeam.entries(party, ENCOUNTER)
	assert_eq(_ids(team), ["kame", "sika", "nafi", "awa", "abena", "ndeye"])
	assert_eq(String(team[0].arme), "sabre", "l'arme choisie par le joueur")
	assert_eq(String(team[0].impregnation), "vent")


func test_fallen_companion_is_not_written_back() -> void:
	# Tidiane, l'être cher tombé à la brèche, n'est plus dans la partie : il ne revient pas.
	var party := _party(["kame", "sika", "nafi", "awa"], [])
	assert_false("tidiane_guerrier" in _ids(PartyTeam.entries(party, ENCOUNTER)))


func test_required_twins_join_the_actives_first() -> void:
	var party := _party(["kame", "nafi", "awa", "abena"], ["sika", "ndeye"])
	var ids := _ids(PartyTeam.entries(party, ENCOUNTER))
	assert_eq(ids.slice(0, 4), ["kame", "sika", "nafi", "awa"])
	assert_true("abena" in ids.slice(4), "le dernier actif passe remplaçant")


func test_reserve_is_capped() -> void:
	var party := _party(["kame", "sika"], ["a1", "a2", "a3", "a4", "a5", "a6"])
	assert_eq(PartyTeam.entries(party, ENCOUNTER).size(), 2 + PartyTeam.RESERVE_MAX)


func test_missing_settings_come_from_the_written_team() -> void:
	var party := PartyState.from_dict({"chef": "kame", "actifs": ["kame", "sika"],
		"membres": {"kame": {}, "sika": {}}})
	var team := PartyTeam.entries(party, ENCOUNTER)
	assert_eq(String(team[0].get("impregnation", "")), "souffle_du_roi")
