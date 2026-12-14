extends GutTest
## Réglages de rendu et mesure de fluidité du jeu 2D.


func _tiers() -> QualityTiers:
	var tiers := QualityTiers.load_default()
	tiers.tiers = tiers.tiers.duplicate(true)
	tiers.change(DataFile.load_dict(Boot2D.GRAPHICS).tiers)
	return tiers


## Constat du 14/12 : la 2D héritait du plafond (30 images/s) et du rendu à 75 % du S21 en 3D.
func test_the_s21_plays_the_2d_game_at_sixty_and_sharp() -> void:
	var tiers := _tiers()
	var id := tiers.pick("SM-G991B", true)
	assert_eq(int(tiers.settings(id).max_fps), 60)
	for tier: String in tiers.order:
		assert_eq(float(tiers.settings(tier).render_scale), 1.0, "%s : corps de combat nets" % tier)
		for key in QualityTiers.KEYS:
			assert_true(tiers.settings(tier).has(key), "%s garde %s" % [tier, key])
	assert_eq(int(tiers.settings("bas").max_fps), 30)


func test_the_log_reports_freezes_and_averages_by_part() -> void:
	var perf: PerfLog2D = autofree(PerfLog2D.new())
	for i in 99:
		perf.add_frame("couloir", 16.0, 5.0)
	perf.add_frame("couloir", 120.0, 5.0)
	perf.add_frame("couloir/combat", 20.0, 9.0)
	var lines := perf.report()
	assert_eq(lines.size(), 2)
	assert_eq(int(lines[0].gels), 1)
	assert_eq(float(lines[0].ms_pire), 120.0)
	assert_eq(float(lines[0].ms_p95), 16.0)
	assert_eq(str(lines[1].partie), "couloir/combat")
