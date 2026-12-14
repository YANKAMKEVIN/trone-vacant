extends GutTest
## Le contact doit tomber sur la phase du clip, qui ne doit pas être relancé pendant l'élan.

class CastStage extends BattleStage:
	var plays: Array[Dictionary] = []

	func play_clip(uid: String, usage: String) -> float:
		plays.append({"uid": uid, "usage": usage})
		return super.play_clip(uid, usage)


func _check(id: String, speed: float, gated: bool) -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.start()
	var stage := CastStage.new()
	stage.speed = speed
	add_child_autofree(stage)
	stage.build(battle)
	var director := BattleDirector.new(stage, battle)
	var body := stage.figure("alma").get_child(0) as CharacterModel
	var phases: Array[float] = []
	var announced: Array[float] = []
	director.impact_ahead.connect(func(_actor: String, _targets: Array, seconds: float) -> void:
		announced.append(seconds))
	director.impact_reached.connect(func(_a: String, _t: Array, _k: int, _at: int) -> void:
		phases.append(body.player.current_animation_position))
	if gated:
		director.impact_gate = func(_a: String, _t: Array) -> void: pass
	var event := {"uid": "alma", "technique": id}
	var plan := director.plan_of(event)
	var shown := [0]
	var targets: Array[String] = ["kame" if id == "soin" else "garde_essomba#1"]
	await director._action(plan, "alma", targets, func() -> void: shown[0] += 1)
	var casts := stage.plays.filter(func(p: Dictionary) -> bool:
		return p.uid == "alma" and BattleMotions.legacy(p.usage) == "incantation")
	assert_eq(casts.size(), 1, "%s ×%s : un seul lancement du corps" % [id, speed])
	assert_eq(shown[0], 1)
	assert_eq(phases.size(), 1)
	assert_almost_eq(phases[0], CombatClips.impact_of("incantation"), 0.06 * speed,
		"l'effet arrive au marqueur du clip, pas au lancement de l'incantation")
	var lead := director._read_lead() if gated else 0.0
	assert_almost_eq(announced[0], lead + (float(plan.anticipation)
		+ CombatClips.impact_of("incantation")) / speed, 0.001)


func test_spells_and_heals_wait_for_one_cast_at_all_battle_speeds() -> void:
	for speed in [1.0, 1.5, 2.0]:
		for id in ["foudre", "soin"]:
			await _check(id, speed, true)


func test_autoplay_also_waits_for_the_cast_marker() -> void:
	await _check("foudre", 2.0, false)


func test_missing_cast_clip_uses_the_short_body_motion_without_hanging() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := CastStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var body := stage.figure("alma").get_child(0) as CharacterModel
	body.player.get_animation_library(CombatClips.LIBRARY).remove_animation("incantation")
	var director := BattleDirector.new(stage, battle)
	assert_almost_eq(director._gesture("alma", "incantation", "kame"), 0.2, 0.001)
	assert_eq(stage.plays.size(), 1)
