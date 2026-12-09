extends SceneTree
## Captures du récit pour relecture (PR) : le bouton contextuel devant le trône, une réplique en
## plan sur l'épaule, les choix, puis une cinématique. Enregistre build/captures/recit_*.png.
## Usage : godot --path . -s tools/capture/capture_recit.gd -- [--graphismes=haut]
## (sur une machine sans écran : xvfb-run -s "-screen 0 2340x1080x24" godot … --rendering-driver opengl3)

var boot: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	boot = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	graphics.apply_to_scene(boot.place)
	var place: Place = boot.place
	place.state.flags.clear()
	place.player.global_position = Vector3(0.0, 0.0, -5.2)
	place.player.set_facing(0.0)
	place.camera_rig.snap()
	await _frames(40)
	_save("recit_1_bouton")
	place.story.act()
	await create_timer(1.6, true, true).timeout
	_save("recit_2_replique")
	for guard in 40:
		if place.story.choices.visible:
			break
		place.story.panel.tap()
		place.story.panel.tap()
		await _frames(2)
	await create_timer(0.5, true, true).timeout
	place.story.choices.tap(0)
	await _frames(3)
	_save("recit_3_choix")
	await create_timer(0.5, true, true).timeout
	while place.story.is_playing():
		place.story.panel.tap()
		place.story.panel.tap()
		await _frames(2)
	await create_timer(0.6, true, true).timeout
	_save("recit_4_objectif")
	await create_timer(5.0, true, true).timeout
	place.story.play("essai_chanson")
	await create_timer(2.6, true, true).timeout
	_save("recit_5_cinematique")
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(name: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
