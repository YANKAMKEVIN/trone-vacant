extends GutTest
## La mise en scène jouée dans la vraie scène : chaque effet et chaque trajet s'affiche puis
## s'efface ; chaque attaque liée montre ses conséquences une seule fois, après l'accroche de
## l'esquive et de la parade ; la caméra revient au plan large.

const FAST: float = 8.0


func after_each() -> void:
	Engine.time_scale = 1.0


func _scene() -> BattleScene:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, FAST)
	scene.stage.speed = FAST
	add_child_autofree(scene)
	return scene


func _uids(scene: BattleScene, ally: bool) -> Array[String]:
	var out: Array[String] = []
	for c in scene.battle.fighters:
		if c.active and c.is_ally() == ally:
			out.append(c.uid)
	return out


func test_every_effect_appears_then_clears() -> void:
	var scene := _scene()
	await wait_physics_frames(2)
	var fx := scene.stage.fx
	var before := fx.get_child_count()
	for kind in BattleStaging.EFFECTS:
		if kind in ["chaine", "arc_electrique"]:
			fx.link(kind, [Vector3(1, 1, 0), Vector3(2, 1, 1), Vector3(3, 1, 0)] as Array[Vector3], Color.WHITE)
		else:
			fx.spawn(kind, Vector3(2, 0, 1), Color("3fd9c8"), 1.6, Vector3(-2, 1, 1))
	assert_gt(fx.get_child_count(), before + BattleStaging.EFFECTS.size() - 4, "les effets sont posés")
	for path in BattleStaging.PATHS:
		await fx.travel(path, Vector3(-2, 1, 1), Vector3(2, 1, 1), Color("ff8a2a"), 0.3)
	await wait_seconds(2.5 / FAST + 0.4)
	assert_lte(fx.get_child_count(), before, "tout s'est effacé")


func test_linked_attacks_show_once_after_the_gate() -> void:
	var scene := _scene()
	await wait_physics_frames(2)
	var allies := _uids(scene, true)
	var enemies := _uids(scene, false)
	var log: Array[String] = []
	scene.director.impact_gate = func(_a: String, _t: Array) -> void: log.append("gate")
	for id in BattleStaging.shared().data["liees"]:
		if not scene.battle.catalog.techniques.has(id):
			continue
		log.clear()
		var targets: Array = enemies if String(scene.battle.catalog.technique(id).get("cible", "")).begins_with("ennemi") else allies
		var event := {"type": "action", "uid": allies[0], "technique": id, "nom": id,
			"categorie": "liee", "cibles": targets}
		var group: Array[Dictionary] = [{"type": "liee", "uid": allies[1]}]
		await scene.director.play(event, group, func() -> void: log.append("show"))
		assert_eq(log, ["gate", "show"] as Array[String], id)
	await wait_seconds(0.6)
	assert_true(scene.stage.camera.transform.is_equal_approx(scene.director.cam.home), "plan large")


func test_impact_is_announced_before_it_lands() -> void:
	var scene := _scene()
	await wait_physics_frames(2)
	var enemies := _uids(scene, false)
	var allies := _uids(scene, true)
	var heard: Array = []
	scene.director.impact_ahead.connect(func(a: String, t: Array, s: float) -> void: heard.append([a, t, s]))
	var shown := [false]
	var event := {"type": "action", "uid": enemies[0], "technique": "frapper_garde", "nom": "Frapper",
		"categorie": "frapper", "cibles": [allies[0]]}
	await scene.director.play(event, [] as Array[Dictionary], func() -> void:
		shown[0] = true
		assert_eq(heard.size(), 1, "annoncé avant l'impact"))
	assert_true(shown[0])
	assert_eq(heard[0][0], enemies[0])
	assert_gt(float(heard[0][2]), 0.0, "il reste du temps pour réagir")
	await wait_seconds(0.3)
	assert_true(scene.stage.figure(enemies[0]).position.is_equal_approx(scene.stage.home_of(enemies[0]).origin), "revenu à sa place")


func test_reduced_motion_keeps_the_wide_shot() -> void:
	var scene := _scene()
	scene.stage.reduced_motion = true
	await wait_physics_frames(2)
	scene.director.cam.reduced_motion = true
	var allies := _uids(scene, true)
	var enemies := _uids(scene, false)
	var event := {"type": "action", "uid": allies[1], "technique": "foudre", "nom": "Foudre",
		"categorie": "voie", "cibles": [enemies[0]]}
	await scene.director.play(event, [] as Array[Dictionary], func() -> void: pass)
	assert_true(scene.stage.camera.transform.is_equal_approx(scene.director.cam.home))


## Bogue du lot A2 : l'élan du clip de frappe allongeait le chemin jusqu'à l'impact sans que la
## fenêtre de défense le sache (le cercle se posait 0,3 s avant le coup). L'annonce doit tomber
## sur l'impact réel, à 0,15 s près (le moteur en garde ~0,1 s sans clip).
func test_announced_impact_matches_the_real_one_with_a_clip() -> void:
	var scene := _scene()
	await wait_physics_frames(2)
	var enemies := _uids(scene, false)
	var allies := _uids(scene, true)
	scene.stage.speed = 1.0
	var said := [0.0]
	var heard_at := [0]
	scene.director.impact_ahead.connect(func(_a: String, _t: Array, s: float) -> void:
		said[0] = s
		heard_at[0] = Time.get_ticks_usec())
	var gate_at := [0]
	scene.director.impact_gate = func(_a: String, _t: Array) -> void: gate_at[0] = Time.get_ticks_usec()
	var event := {"type": "action", "uid": enemies[0], "technique": "frapper_garde", "nom": "Frapper",
		"categorie": "frapper", "cibles": [allies[0]]}
	await scene.director.play(event, [] as Array[Dictionary], func() -> void: pass)
	var real := float(gate_at[0] - heard_at[0]) / 1_000_000.0
	assert_gt(scene.stage.clip_impact(enemies[0], "frappe"), 0.0, "le garde a son clip de frappe")
	assert_almost_eq(said[0], real, 0.15, "annonce %.2f s, impact réel %.2f s" % [said[0], real])


func test_prewarm_does_not_flash_fire_or_fog_in_front_of_camera() -> void:
	var fx := BattleFx.new()
	add_child_autofree(fx)
	var camera := Camera3D.new()
	fx.add_child(camera)
	fx.camera = camera
	var original := FxParticles.ramp("feu").duplicate()
	fx.prewarm()
	var count := 0
	for child in fx.get_children():
		if child is CPUParticles3D:
			count += 1
			for color in child.color_ramp.colors:
				assert_lte(color.a, 0.011)
	assert_gt(count, 1)
	assert_eq(FxParticles.ramp("feu").colors, original.colors, "le vrai feu reste intact")
