extends GutTest
const Timing = preload("res://game/story/performance_walk_timing.gd")
func _take(distance: float) -> Dictionary:
	return {"duree":3.7, "rythme_marche":{"vitesse":1.2}, "plans":[{"duree":3.7}],
		"heros":{"sika":[{"temps":0.,"position":[0,0]}, {"temps":.35,"position":[0,0]},
		{"temps":3.35,"position":[0,-distance]}, {"temps":3.7,"position":[0,-distance]}]}}
func test_near_and_far_approaches_keep_a_walk_and_the_same_arrival() -> void:
	for distance: float in [0., .2, .8, 3.8, 7.8]:
		var spec := _take(distance)
		var frames: Array = spec.heros.sika
		Timing.prepare(spec,frames)
		assert_almost_eq(float(frames[1].temps),.35,.0001)
		assert_almost_eq(float(frames[3].temps)-float(frames[2].temps),.35,.0001)
		assert_almost_eq(float(spec.duree),float(spec.plans[0].duree),.0001)
		assert_eq(frames.back().position,[0,-distance])
		var duration := float(frames[2].temps)-float(frames[1].temps)
		assert_lte(1.5*distance/duration,1.201,"ne pas sprinter depuis le bord du déclencheur")
func test_existing_or_composed_takes_are_not_retimed() -> void:
	for kind: String in ["sans_option","plusieurs_plans","accessoire","acteur","contourne_heros","contourne_decor"]:
		var spec := _take(7.8)
		match kind:
			"sans_option": spec.erase("rythme_marche")
			"plusieurs_plans": spec.plans.append({"duree":1.})
			"accessoire": spec.objets={"cle":[]}
			"acteur": spec.acteurs={"mere_aya":[]}
			"contourne_heros", "contourne_decor": spec[kind]={"distance":1.}
		var before := spec.duplicate(true)
		Timing.prepare(spec,spec.heros.sika)
		assert_eq(spec,before)
