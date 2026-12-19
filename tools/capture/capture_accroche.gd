extends SceneTree
## Accroche (grappin) dans le banc d'essai : le signal lumineux, puis le balancier sur la corde,
## puis l'arrivée → build/captures/accroche_<signal|balancier|arrivee>.png (caméra suiveuse).
## Usage : godot --path . -s tools/capture/capture_accroche.gd -- --depart=banc_gestes


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var boot: Node = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	if boot.place == null:
		boot.start_place()
	var place = boot.place
	var warmup: Node = boot.get_node_or_null("PreparationShaders")
	if warmup != null:
		await warmup.finished
	await create_timer(3.0).timeout
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var hero = place.player
	hero.global_position = Vector3(9, 0.0, 0.2)
	hero.set_facing(PlayerMotor.facing_yaw(Vector2(0, -8)))
	place.camera_rig.snap()
	for i in 20:
		await physics_frame
	if not place.story.act():
		print("Aucun geste offert")
		quit()
		return
	# Instants choisis sur l'état du geste (le rendu logiciel est plus lent que le jeu).
	while float(hero.gesture.get("wait", 0.0)) > 0.2:
		await physics_frame
	hero.set_physics_process(false)
	await _save("accroche_signal")
	hero.set_physics_process(true)
	while not hero.gesture.is_empty() and float(hero.gesture.t) < 0.45:
		await physics_frame
	hero.set_physics_process(false)
	await _save("accroche_balancier")
	hero.set_physics_process(true)
	while not hero.gesture.is_empty():
		await physics_frame
	await create_timer(1.0).timeout
	await _save("accroche_arrivee")
	quit()


func _save(name: String) -> void:
	for i in 3:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("res://build/captures/%s.png" % name)
	print("Capture : ", name)
