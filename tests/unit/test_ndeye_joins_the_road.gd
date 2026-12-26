extends GutTest
## Ndèye part avec Sika à la fin du chapitre 4 : elle doit être dans l'équipe en partie
## continue, pas seulement dans les départs de débogage. Sans cela ses répliques des chapitres 6
## et 8 se disent sans corps, et la caméra retombe sur Sika.

const SCENES := "res://data/recit/scenes/"


func _joins(scene: String) -> int:
	var steps: Array = DataFile.load_dict(SCENES + scene + ".json").etapes
	for i in steps.size():
		if str(steps[i].get("evenement", "")) == "rejoint" and str(steps[i].get("combattant", "")) == "ndeye":
			return i
	return -1


func test_ndeye_joins_when_she_leaves_the_sanctuary_with_sika() -> void:
	assert_gt(_joins("ch4_08_depart"), 0, "le départ du chapitre 4 l'ajoute à l'équipe")


func test_a_save_made_before_the_fix_gets_her_back_at_the_next_chapter() -> void:
	assert_eq(_joins("ch6_01_reve"), 0, "rattrapage à l'ouverture du chapitre 6")
	assert_eq(_joins("ch8_01_lisiere"), 0, "rattrapage à l'ouverture du chapitre 8")
	assert_eq(_joins("ch10_01_sentier"), 0, "rattrapage à l'ouverture du chapitre 10")


func test_joining_twice_changes_nothing() -> void:
	var party := PartyState.new()
	party.add_member("sika")
	var step := {"combattant": "ndeye", "niveau_relatif": 0}
	assert_true(PartyEvents.apply(party, "rejoint", step))
	assert_false(PartyEvents.apply(party, "rejoint", step), "déjà là : rien ne bouge")
	assert_eq(party.active.count("ndeye") + party.reserve.count("ndeye"), 1)
