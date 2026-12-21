extends GutTest
## Points 37-38 : un impact lourd marque le sol, puis la trace s'éteint et disparaît.

var _cap: int


func before_each() -> void:
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	Engine.max_fps = _cap


func _fx(detail: bool = true) -> BattleFx:
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	stage.fx.load["detail"] = detail
	stage.fx.speed = 4.0
	return stage.fx


func test_heavy_impacts_leave_a_ground_mark_that_fades_out() -> void:
	var fx := _fx()
	var mark := FxResidue.spawn(fx, "eclair_ciel", Vector3(1, 0, 0), Color.WHITE)
	assert_not_null(mark)
	assert_almost_eq(mark.global_position.y, 0.015, 0.01, "posée au sol")
	var start := (mark.material_override as StandardMaterial3D).albedo_color.a
	assert_gt(start, 0.3, "brûlure lisible à l'impact")
	await wait_seconds(0.5)
	assert_true(is_instance_valid(mark), "elle tient avant de s'éteindre")
	await wait_seconds(0.4)
	if is_instance_valid(mark):
		assert_lt((mark.material_override as StandardMaterial3D).albedo_color.a, start, "extinction progressive")
	await wait_seconds(1.0)
	assert_false(is_instance_valid(mark), "puis elle disparaît")


func test_light_hits_low_tier_and_2d_leave_nothing() -> void:
	var fx := _fx()
	assert_null(FxResidue.spawn(fx, "trainee", Vector3.ZERO, Color.WHITE), "coup léger : sol intact")
	var low := _fx(false)
	assert_null(FxResidue.spawn(low, "eclat_lourd", Vector3.ZERO, Color.WHITE), "niveau bas")
	var flat := BattleFx2D.new()
	autofree(flat)
	flat.load["detail"] = true
	assert_false(FxResidue.enabled(flat), "rien en 2D")


func test_marks_are_capped_and_the_oldest_goes_first() -> void:
	var fx := _fx()
	var cap := int(FxResidue.settings().get("max", 6))
	var first := FxResidue.spawn(fx, "onde", Vector3.ZERO, Color.WHITE)
	for i in cap:
		FxResidue.spawn(fx, "onde", Vector3(i, 0, 0), Color.WHITE)
	await wait_process_frames(2)
	assert_false(is_instance_valid(first), "la plus ancienne s'efface")
	assert_eq((fx.get_meta(FxResidue.META) as Array).size(), cap)


func test_every_mapped_style_is_described() -> void:
	var data := FxResidue.settings()
	for kind: String in data.par_impact:
		assert_true(data.styles.has(String(data.par_impact[kind])), "style de %s" % kind)
