extends GutTest
## Trouvailles ([Finds]) : prises une fois (drapeau), objet au sac ou cauris, sac plein.

const PLACE := {"trouvailles": [
	{"id": "jarre", "position": [1, 2], "objet": "baume", "quantite": 2},
	{"id": "bourse", "position": [3, 4], "cauris": 30},
	{"id": "cachee", "position": [5, 6], "objet": "tonique", "si": "ch1.veine"},
]}


func test_take_an_item_once() -> void:
	var state := GameState.new()
	var before := state.party.count("baume")
	var find: Dictionary = PLACE.trouvailles[0]
	assert_eq(Finds.take("lieu", find, state), "Trouvé : Baume ×2")
	assert_eq(state.party.count("baume"), before + 2)
	assert_true(state.flags.get("trouvaille.lieu.jarre", false))
	var left := Finds.available("lieu", PLACE, state.flags)
	assert_eq(left.size(), 1, "la jarre est vide ; la trouvaille cachée attend sa condition")
	assert_eq(str(left[0].id), "bourse")


func test_take_cauris() -> void:
	var state := GameState.new()
	var before := state.party.cauris
	assert_eq(Finds.take("lieu", PLACE.trouvailles[1], state), "Trouvé : 30 cauris")
	assert_eq(state.party.cauris, before + 30)


func test_condition_opens_a_find() -> void:
	var flags := {"ch1.veine": true}
	assert_eq(Finds.available("lieu", PLACE, flags).size(), 3)


func test_full_bag_leaves_the_find() -> void:
	var state := GameState.new()
	state.party.add_item("baume", state.party.bag_max())
	var message := Finds.take("lieu", PLACE.trouvailles[0], state)
	assert_string_contains(message, "plein")
	assert_false(state.flags.has("trouvaille.lieu.jarre"), "elle reste à prendre")


func test_place_data_is_valid() -> void:
	assert_eq(Finds.validate(PLACE), [] as Array[String])
	var broken := {"trouvailles": [{"id": "a", "position": [0, 0], "objet": "licorne"},
		{"id": "a", "position": [0], "cauris": 0}]}
	var problems := " | ".join(Finds.validate(broken))
	assert_string_contains(problems, "objet inconnu")
	assert_string_contains(problems, "identifiant unique")
	assert_string_contains(problems, "cauris")
	assert_string_contains(problems, "position")
