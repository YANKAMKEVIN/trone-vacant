extends GutTest
## Kamé animé : le modèle se charge, ses foulées mesurées correspondent aux données, et ses
## pieds ne glissent pas quand il marche ou court (vision.md : « pieds qui ne glissent jamais »).

const DT: float = 1.0 / 60.0

var kame: KameModel


func before_each() -> void:
	kame = KameModel.new()
	add_child_autofree(kame)
	kame.tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


func test_model_has_the_three_animations() -> void:
	for clip in ["repos", "marche", "course"]:
		assert_true(kame.player.has_animation(clip), clip)
		assert_eq(kame.player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR, clip + " boucle")
	assert_true(kame.skeleton.find_bone(kame.loco.data.foot_bone) >= 0, "pied de référence")


func test_kame_is_a_twelve_year_old() -> void:
	var box := AABB()
	for mesh: MeshInstance3D in kame.model.find_children("*", "MeshInstance3D", true, false):
		box = mesh.get_aabb()
	assert_almost_eq(box.size.y, 1.35, 0.05, "1,35 m, comme dans la démo validée")


func test_strides_in_data_match_the_model() -> void:
	var probe: Node3D = (load(kame.loco.data.model) as PackedScene).instantiate()
	add_child_autofree(probe)
	for gait in Locomotion.GAITS:
		var measured := StrideMeter.measure(probe, kame.loco.clips[gait], kame.loco.data.foot_bone)
		var stored: Dictionary = kame.loco.stride[gait]
		assert_almost_eq(stored.distance, measured.distance, 0.01, gait + " : relancer mesurer_foulees.gd")
		assert_almost_eq(stored.duration, measured.duration, 0.001, gait)
		assert_almost_eq(stored.offset, measured.offset, 0.02, gait)


func test_feet_do_not_slide_when_walking() -> void:
	_assert_planted_foot(kame.loco.natural_speed("walk"))


func test_feet_do_not_slide_when_running() -> void:
	_assert_planted_foot(kame.loco.natural_speed("run"))


func test_feet_do_not_slide_at_half_walk() -> void:
	_assert_planted_foot(kame.loco.natural_speed("walk") * 0.5)


func test_lean_follows_turns_and_stays_bounded() -> void:
	for i in 120:
		kame.animate(2.5, 6.0, DT)
	var max_lean := deg_to_rad(float(kame.loco.data.lean.max_deg))
	assert_almost_eq(absf(kame.lean), max_lean, 0.01, "inclinaison bornée")
	for i in 120:
		kame.animate(2.5, 0.0, DT)
	assert_almost_eq(kame.lean, 0.0, 0.01, "se redresse en ligne droite")


## Kamé avance vers −z à [param speed] ; pendant l'appui (pied au plus bas), le pied ne doit
## presque pas bouger dans le monde. On ignore les images de contact (attaque du talon), où
## le pied finit de se poser : on juge les 80 % les plus posés.
func _assert_planted_foot(speed: float) -> void:
	var samples: Array[Vector3] = []
	for i in 240:
		kame.position.z -= speed * DT
		kame.animate(speed, 0.0, DT)
		kame.tree.advance(DT)
		if i >= 60:
			samples.append(kame.foot_position())
	var floor_y := INF
	for p in samples:
		floor_y = minf(floor_y, p.y)
	var slides: Array[float] = []
	for i in range(1, samples.size()):
		if samples[i].y < floor_y + StrideMeter.PLANTED and samples[i - 1].y < floor_y + StrideMeter.PLANTED:
			var step := Vector2(samples[i].x - samples[i - 1].x, samples[i].z - samples[i - 1].z)
			slides.append(step.length() / DT)
	slides.sort()
	assert_true(slides.size() > 10, "le pied se pose (%d images)" % slides.size())
	if slides.is_empty():
		return
	var typical: float = slides[int(slides.size() * 0.8)]
	assert_true(typical < speed * 0.08, "glissement %.2f m/s pour %.2f m/s" % [typical, speed])


func test_body_leans_forward_to_start_and_back_to_stop() -> void:
	# Le poids du corps (exploration, lot 2) : penché en avant au départ, en arrière à l'arrêt.
	var forward := 0.0
	var speed := 0.0
	for i in 12:
		speed = minf(speed + 14.0 * DT, 3.73)
		kame.animate(speed, 0.0, DT)
		forward = minf(forward, kame.pitch)
	assert_true(forward < -deg_to_rad(2.0), "départ : penché en avant (%.1f°)" % rad_to_deg(forward))
	for i in 60:
		kame.animate(3.73, 0.0, DT)
	assert_almost_eq(kame.pitch, 0.0, 0.01, "allure régulière : droit")
	var back := 0.0
	for i in 12:
		speed = maxf(speed - 20.0 * DT, 0.0)
		kame.animate(speed, 0.0, DT)
		back = maxf(back, kame.pitch)
	assert_true(back > deg_to_rad(2.0), "arrêt : se reçoit en arrière (%.1f°)" % rad_to_deg(back))
	var limit := deg_to_rad(float(kame.loco.data.poids.max_deg)) + 1e-4
	assert_true(absf(forward) <= limit and back <= limit, "bascule bornée")
