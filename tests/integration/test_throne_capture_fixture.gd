extends GutTest
## Le diagnostic natif conserve le vrai roi et le départ du prologue, sans jouer le récit.

func test_throne_fixture_has_the_king_and_does_not_start_the_arrival_scene() -> void:
	var helper := load("res://tools/capture/capture_throne_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.call("_place", get_tree())
	autofree(place)
	var body := StagingCast.find(place, place.story.cast, "ndoumbe")
	assert_false(body.is_empty())
	assert_not_null(body.get("skeleton"))
	assert_false(place.story.is_playing())
	assert_almost_eq(place.player.position.x, -5.2, 0.1)
