extends GutTest
## Lumière des lieux peints selon le moment du récit ([PlaceLight2D]).

const MOMENTS: Array[String] = ["matin", "jour", "soir", "nuit"]


func _place(id: String, moment: String) -> Place2D:
	var state := Boot.debug_state("chapitre1")
	state.place = id
	state.moment = moment
	state.position = Vector3.ZERO
	state.flags["eclairage"] = ""
	ChapterCards.mark_seen(state.flags)
	var place := Place2D.create(state)
	add_child_autofree(place)
	return place


func _tint(id: String, moment: String) -> Color:
	return PlaceLight2D.tint(MapLayout2D.load_place(id).data, id, "", moment, moment)


func test_a_painting_is_untouched_at_its_own_moment() -> void:
	for id: String in PlaceLight2D.data().lieux:
		var spec: Dictionary = PlaceLight2D.data().lieux[id]
		assert_eq(PlaceLight2D.tint({}, id, "", str(spec.peint), str(spec.peint)), Color.WHITE, id)


func test_every_outdoor_place_changes_with_the_moment() -> void:
	for id: String in PlaceLight2D.data().lieux:
		if not bool((PlaceLight2D.data().lieux[id] as Dictionary).get("ciel", true)):
			continue
		var seen: Array[Color] = []
		for moment in MOMENTS:
			var shade := _tint(id, moment)
			assert_false(shade in seen, "%s : %s se distingue des autres moments" % [id, moment])
			seen.append(shade)
		assert_lt(_tint(id, "nuit").get_luminance(), _tint(id, "jour").get_luminance(), "%s : la nuit est plus sombre" % id)


func test_the_story_lighting_wins() -> void:
	var map := {"eclairages": {"nuit": "112233"}, "moments": {"soir": "445566"}}
	assert_eq(PlaceLight2D.tint(map, "cercle_rois", "nuit", "soir", "soir"), Color("112233"))
	assert_eq(PlaceLight2D.tint(map, "cercle_rois", "", "soir", "soir"), Color("445566"))


## Une peinture de nuit éclaircie pour le jour ne doit pas brûler les corps.
func test_bodies_are_never_overexposed() -> void:
	var place := await _ready_place("sentier_brumes", "jour")
	var shade := (place.get_node("Eclairage") as CanvasModulate).color
	var body := shade * place.world.modulate
	assert_gt(shade.r, 1.0)
	assert_lt(maxf(body.r, maxf(body.g, body.b)), 1.001)


## Défaut vu le 14/12 : le matin, la porte du refuge montrait encore la lune.
func test_the_refuge_opens_on_daylight() -> void:
	var day := await _ready_place("refuge_maitres", "matin")
	var night := await _ready_place("refuge_maitres", "nuit")
	assert_not_null((day.get_node("Couche_fond") as Sprite2D).material)
	assert_null((night.get_node("Couche_fond") as Sprite2D).material)


func test_low_tier_has_no_cloud_shadows() -> void:
	var before := Graphics.tier
	Graphics.tier = "bas"
	var place := await _ready_place("cercle_rois", "jour")
	var mat := (place.get_node("Air") as Sprite2D).material as ShaderMaterial
	assert_eq(float(mat.get_shader_parameter("cloud")), 0.0)
	Graphics.tier = before


func _ready_place(id: String, moment: String) -> Place2D:
	var place := _place(id, moment)
	await wait_physics_frames(2)
	return place


## Retour de Kevin (15/12, S24) : personnages et décors « hyper sombres ».
func test_dark_paintings_are_lifted_within_bounds() -> void:
	var lifts: Dictionary = DataFile.load_dict(PlaceLight2D.LIFT).lieux
	assert_gt(lifts.size(), 10, "les lieux peints sombres sont relevés")
	for id: String in lifts:
		var gain := PlaceLight2D.lift(id)
		assert_between(gain, 1.0, 1.6, "%s : gain borné" % id)
	assert_eq(PlaceLight2D.lift("lieu_inconnu"), 1.0)


func test_bodies_never_go_below_the_floor_at_night() -> void:
	var night := Color("8e9ecb")
	var seen := night * PlaceLight2D.body_balance(night)
	for c in [seen.r, seen.g, seen.b]:
		assert_gte(c, PlaceLight2D.BODY_FLOOR - 0.001, "un corps de nuit reste lisible")
	var bright := Color(1.4, 1.2, 1.0)
	var neutral := bright * PlaceLight2D.body_balance(bright)
	assert_almost_eq(neutral.r, 1.0, 0.001)
	assert_almost_eq(neutral.g, 1.0, 0.001)
