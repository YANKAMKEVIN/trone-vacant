extends RefCounted
## Travail de capture_photo.gd, chargé après coup (il voit les autoloads).

var boot: Node
var tree: SceneTree
var root: Window


func run(t: SceneTree) -> void:
	tree = t
	root = t.root
	var tier := "haut"
	var start := "salle_du_trone"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--depart="):
			start = arg.get_slice("=", 1)
		elif arg == "--langue=en":
			I18n.set_language("en")
	root.get_node("Settings").open("user://reglages_capture.json")
	root.get_node("Settings").values.switches["mouvements_reduits"] = true
	if not "--langue=en" in OS.get_cmdline_user_args():
		I18n.set_language("fr")
	var saves: Node = root.get_node("Saves")
	saves.open("capture")
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % start))
	state.party.add_member("alma")
	saves.reset(state)  # emplacement « capture » seulement
	boot = load("res://game/boot/boot.tscn").instantiate()
	boot.slot_override = "capture"
	root.add_child(boot)
	root.get_node("Graphics").apply(tier)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	boot.start_place()
	await _until(func() -> bool: return boot.menu_layer != null and boot.warmup == null)
	await _wait(1.5)
	_save("photo_0_exploration")
	var layer: MenuLayer = boot.menu_layer
	layer.open()
	await _until(func() -> bool: return layer.menu.shown)
	_save("photo_1_menu")
	layer.menu.open_entry("photo")
	await _until(func() -> bool: return layer.photo != null)
	await _wait(0.5)
	var photo: PhotoMode = layer.photo
	_save("photo_2_mode")
	photo.rules.orbit(Vector2(-260, -40))
	photo.panel._pick_filter("aube")
	await _wait(0.3)
	_save("photo_3_aube")
	photo.panel.visible = false
	photo.rules.set_zoom(0.75)
	photo.rules.set_tilt(-0.45)
	photo.rules.set_blur(1.0)
	photo.panel._pick_filter("laiton")
	photo._apply()
	await _wait(0.3)
	_save("photo_4_serre_laiton")
	photo.panel.visible = true
	photo.rules.set_zoom(0.2)
	photo.rules.set_tilt(0.0)
	photo.rules.companions = false
	photo.panel._pick_filter("brume")
	photo._apply()
	await _wait(0.3)
	_save("photo_5_sans_compagnons")
	var result: Dictionary = await photo.shoot()
	await _wait(0.4)
	_save("photo_6_annonce")
	print("Photo enregistrée : ", result)
	if result.get("ok", false):
		var image := Image.load_from_file(ProjectSettings.globalize_path(result.path))
		image.save_png("res://build/captures/photo_7_image.png")
		DirAccess.remove_absolute(result.path)
	photo.close()
	tree.quit()


func _until(done: Callable) -> void:
	while not done.call():
		await tree.process_frame
	for i in 3:
		await tree.process_frame


func _wait(seconds: float) -> void:
	await tree.create_timer(seconds, true, false, true).timeout


func _save(name: String) -> void:
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
