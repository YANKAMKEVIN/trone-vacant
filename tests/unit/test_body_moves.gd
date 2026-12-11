extends GutTest
## Quand le corps joue l'arrêt et le demi-tour en course ([BodyMoves]).

var moves: BodyMoves


func before_each() -> void:
	moves = BodyMoves.load_default()


func test_releasing_the_stick_while_running_plays_the_stop() -> void:
	assert_eq(moves.trigger(3.7, 3.73, 0.0, 0.0, 0.0), "arret")
	assert_eq(moves.clip_of("arret"), "arret_course")


func test_walking_stops_without_a_clip() -> void:
	assert_eq(moves.trigger(1.2, 3.73, 0.0, 0.0, 0.0), "", "en marche, le poids du corps suffit")


func test_pulling_back_while_running_plays_the_half_turn() -> void:
	assert_eq(moves.trigger(3.7, 3.73, 1.0, 0.0, PI), "demi_tour")
	assert_eq(moves.trigger(3.7, 3.73, 1.0, 0.3, 0.3 - deg_to_rad(170.0)), "demi_tour", "de l'autre côté du cercle")


func test_a_wide_turn_stays_a_turn() -> void:
	assert_eq(moves.trigger(3.7, 3.73, 1.0, 0.0, deg_to_rad(120.0)), "", "un virage, pas un demi-tour")
	assert_eq(moves.trigger(3.7, 3.73, 1.0, 0.0, 0.0), "", "tout droit")


func test_no_moves_without_data() -> void:
	assert_eq(BodyMoves.from_data({}).trigger(3.7, 3.73, 0.0, 0.0, 0.0), "")
