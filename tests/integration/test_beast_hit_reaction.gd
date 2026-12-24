extends GutTest
## Point 19 : une bête recule dans le sens du coup, à sa mesure, puis revient à sa place.

var _cap: int


func before_each() -> void:
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	Engine.max_fps = _cap


func _setup(height: float) -> Array:
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	var beast := Node3D.new()
	beast.set_meta("taille", height)
	beast.position = Vector3(2, 0, 0)
	stage.add_child(beast)
	return [stage, beast]


func test_a_hit_pushes_the_beast_away_from_its_source_then_back_home() -> void:
	var made := _setup(1.0)
	var stage: BattleStage = made[0]
	var beast: Node3D = made[1]
	var tw := BeastHitReaction.play(stage, beast, stage.to_global(Vector3(-2, 0, 0)), true)
	assert_not_null(tw)
	# Le recul dure 0,07 s : on avance le tween à la main jusqu'au bout du recul, au lieu
	# d'échantillonner des images (une image de CI lente sautait le sommet).
	tw.pause()
	var duration := float(BeastHitReaction.settings().get("duree", 0.2)) / maxf(stage.speed, 0.01)
	tw.custom_step(duration * 0.3)
	assert_gt(beast.position.x - 2.0, 0.1, "recul net, du côté opposé au coup")
	assert_lt(beast.scale.y, 0.99, "elle se tasse")
	tw.play()
	while tw.is_running():
		await wait_process_frames(1)
	assert_almost_eq(beast.position.x, 2.0, 0.001, "retour à sa place")
	assert_almost_eq(beast.scale.y, 1.0, 0.001)


func test_bigger_beasts_recoil_less_and_reduced_motion_halves_it() -> void:
	var small := BeastHitReaction.recoil(0.8, false, false)
	var big := BeastHitReaction.recoil(3.0, false, false)
	assert_gt(small, big, "un grand corps encaisse")
	assert_almost_eq(BeastHitReaction.recoil(1.6, true, true), BeastHitReaction.recoil(1.6, true, false) * 0.5, 0.0001)


func test_structures_do_not_move() -> void:
	var made := _setup(2.0)
	var beast: Node3D = made[1]
	beast.set_meta("immobile", true)
	assert_null(BeastHitReaction.play(made[0], beast, Vector3.ZERO, true))
	assert_eq(beast.position, Vector3(2, 0, 0))
