extends GutTest


func test_p95() -> void:
	var samples := PackedFloat32Array()
	for i in 100:
		samples.append(float(i + 1))
	assert_eq(PerfBudget.p95(samples), 95.0)
	assert_eq(PerfBudget.p95(PackedFloat32Array()), 0.0)
	assert_eq(PerfBudget.p95(PackedFloat32Array([7.0])), 7.0)


func test_overruns() -> void:
	var budget := PerfBudget.load_default()
	assert_eq(budget.reference_tier, "moyen", "mesure de référence : A53 au niveau moyen")
	assert_eq(budget.overruns("moyen", {"frame_ms_p95": 12.0, "draw_calls": 100}), [] as Array[String])
	var over := budget.overruns("moyen", {"frame_ms_p95": 20.0, "triangles": 10})
	assert_eq(over.size(), 1)
	assert_string_contains(over[0], "frame_ms_p95")
	assert_eq(budget.overruns("ultra", {}).size(), 1)


func test_every_graphics_tier_has_a_budget() -> void:
	var budget := PerfBudget.load_default()
	for tier in QualityTiers.load_default().order:
		for key in PerfBudget.LIMIT_KEYS:
			assert_true(budget.limits(tier).has(key), "%s.%s" % [tier, key])
