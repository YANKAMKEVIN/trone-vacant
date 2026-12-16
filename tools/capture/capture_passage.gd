extends SceneTree
## Caméra de passage dans le banc d'essai : le même saut du vide, sans puis avec la caméra de
## passage (en l'air, puis à l'arrivée) → build/captures/passage_<avant|apres>_<air|arrivee>.png.
## Usage : godot --path . -s tools/capture/capture_passage.gd -- --depart=banc_gestes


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
	var rig: FollowCamera = place.camera_rig
	var saved: Dictionary = rig.settings.get("passage", {})
	for phase: String in ["avant", "apres"]:
		rig.settings["passage"] = {} if phase == "avant" else saved
		var hero = place.player
		hero.global_position = Vector3(-5, 1.2, -4.9)
		hero.set_facing(PlayerMotor.facing_yaw(Vector2(0, -3)))
		rig.snap()
		for i in 20:
			await physics_frame
		if not place.story.act():
			print("Aucun geste offert")
			continue
		await create_timer(0.45).timeout
		_save("passage_%s_air" % phase)
		await create_timer(0.9).timeout
		_save("passage_%s_arrivee" % phase)
		await create_timer(3.0).timeout
	quit()


func _save(name: String) -> void:
	for i in 3:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("res://build/captures/%s.png" % name)
	print("Capture : ", name)
