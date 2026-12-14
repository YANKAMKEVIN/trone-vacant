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
	assert_eq(budget.reference_tier, "moyen", "mesure de référence : S21 au niveau moyen")
	assert_eq(budget.overruns("moyen", {"frame_ms_p95": 12.0, "draw_calls": 100}), [] as Array[String])
	var over := budget.overruns("moyen", {"frame_ms_p95": 40.0, "triangles": 10})
	assert_eq(over.size(), 1)
	assert_string_contains(over[0], "frame_ms_p95")
	assert_eq(budget.overruns("ultra", {}).size(), 1)


func test_every_graphics_tier_has_a_budget() -> void:
	var budget := PerfBudget.load_default()
	for tier in QualityTiers.load_default().order:
		for key in PerfBudget.LIMIT_KEYS:
			assert_true(budget.limits(tier).has(key), "%s.%s" % [tier, key])


func test_s21_budget_sits_between_tiers() -> void:
	# Relevé pour le S21 (11 décembre) : au-dessus du niveau bas, sous le haut (S24).
	var budget := PerfBudget.load_default()
	for key in ["draw_calls", "triangles", "shadow_lights"]:
		assert_true(float(budget.limits("bas")[key]) <= float(budget.limits("moyen")[key]), key)
		assert_true(float(budget.limits("moyen")[key]) <= float(budget.limits("haut")[key]), key)
	assert_gte(float(budget.limits("moyen").triangles), 600000.0)


func test_probe_summarizes_frame_time_parts() -> void:
	# Mesure du S21 (11 décembre) : savoir si le processeur ou la carte graphique limite.
	var parts := {"process": PackedFloat32Array([2.0, 4.0]), "rendu_gpu": PackedFloat32Array()}
	var summary := PerfProbe.summarize(parts)
	assert_eq(summary.process, {"moy": 3.0, "p95": 4.0})
	assert_eq(summary.rendu_gpu, {"moy": 0.0, "p95": 0.0})


func test_probe_counts_slow_frames_for_a_combat_measure() -> void:
	# Le coût de la cuisson des gestes (PR 214) se voit en à-coups : images de plus de 50 ms.
	var samples := PackedFloat32Array([16.7, 33.3, 50.0, 51.0, 180.0])
	assert_eq(PerfProbe.slow_frames(samples), 2)
	assert_eq(PerfProbe.slow_frames(PackedFloat32Array()), 0)
	assert_eq(PerfProbe._samples_max(samples), 180.0)
