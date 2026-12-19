extends GutTest
## Régression visible : les petits pas libres faisaient piétiner Kamé pendant l'avance.

var _flags: Dictionary
var _guard: Dictionary
var _cap: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_guard = BattleMotions.data().appuis.garde.duplicate(true)
	_cap = Engine.max_fps
	HeroNames.flags = {}
	Engine.max_fps = 60


func after_each() -> void:
	HeroNames.flags = _flags
	BattleMotions.data().appuis.garde = _guard
	Engine.max_fps = _cap


func _approach(d: BattleDirector, done: Array[bool]) -> void:
	await BattleApproach.close(d, "kame", "garde_essomba#1", "estoc")
	done[0] = true


func _cadence(guard: Dictionary) -> float:
	BattleMotions.data().appuis.garde = guard
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var director := BattleDirector.new(stage, battle)
	director._motion_id = "frapper_lance"
	await wait_process_frames(2)
	var feet := BattleFootwork.of(stage.figure("kame"))
	var done: Array[bool] = [false]
	var times: Array[float] = []
	var steps: Array[int] = []
	_approach(director, done)
	for frame in 600:
		await wait_process_frames(1)
		if done[0]:
			break
		if not feet.active or feet.progress >= 0.99:
			continue
		if steps.is_empty() or feet.step_index > steps[-1]:
			steps.append(feet.step_index)
			times.append(Time.get_ticks_usec() / 1000000.0)
	assert_true(done[0], "l'avance se termine")
	assert_gt(times.size(), 4, "plusieurs vrais appuis observés")
	var peak := 0.0
	# Fenêtre de trois appuis : évite qu'une seule image tardive fausse la mesure à 60 Hz.
	for i in range(3, times.size()):
		peak = maxf(peak, float(steps[i] - steps[i - 3]) / (times[i] - times[i - 3]))
	stage.queue_free()
	await wait_process_frames(2)
	return peak


func test_real_approach_replaces_the_old_staccato_with_a_readable_cadence() -> void:
	var old := _guard.duplicate(true)
	old.pas_m = 0.38
	old.cadence_max = 1000.0  # ancienne avance : durée indépendante du nombre d'appuis
	var previous := await _cadence(old)
	var current := await _cadence(_guard)
	assert_gt(previous, 8.0, "le banc reproduit le piétinement vu sur le premier film")
	assert_lt(current, float(_guard.cadence_max) + 0.5,
		"cadence lisible, marge de mesure de deux images sur trois appuis")
	print("CADENCE AVANCE avant=", previous, " après=", current, " appuis/s")
