extends GutTest
## Événement de récit « repos » : toute l'équipe retrouve ses PV (veille de l'épreuve de la brume).


func test_rest_event_heals_the_whole_party() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 12)
	assert_true(PartyEvents.handles("repos"))
	assert_true(PartyEvents.apply(party, "repos", {}))
	assert_null(party.member_value("kame", "pv"), "PV absents = PV pleins")


func test_the_mist_trial_is_preceded_by_a_rest() -> void:
	var steps: Array = DataFile.load_dict("res://data/recit/scenes/ch1_05_marchand.json").get("etapes", [])
	assert_true(steps.any(func(s: Dictionary) -> bool: return s.get("evenement", "") == "repos"))
