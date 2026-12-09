extends SceneTree
## Captures de l'écran titre, du menu du royaume et des Réglages pour relecture (PR), à la
## taille d'écran du S24 (2340 × 1080). Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_menus.gd -- [--graphismes=haut]
## Emplacement de sauvegarde « capture » et réglages à part : rien du joueur n'est touché.

var boot: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	root.get_node("Settings").open("user://reglages_capture.json")
	var saves: Node = root.get_node("Saves")
	saves.open("capture")
	saves.reset(GameState.new())  # emplacement « capture » seulement
	boot = load("res://game/boot/boot.tscn").instantiate()
	boot.slot_override = "capture"
	root.add_child(boot)
	root.get_node("Graphics").apply(tier)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	_save("titre_nouvelle")
	boot.title.press("nouvelle_partie")
	await _until(func() -> bool: return boot.menu_layer != null and boot.warmup == null)
	await _wait(0.5)
	saves.state.play_time = 18 * 60.0
	saves.save_now()
	boot.menu_layer.open()
	await _until(func() -> bool: return boot.menu_layer.menu.shown)
	_save("menu_royaume")
	boot.menu_layer.menu.open_entry("reglages")
	await _wait(0.6)
	_save("menu_ouverture")
	await _until(func() -> bool: return not boot.menu_layer.menu.busy)
	await _wait(0.3)
	_save("reglages")
	boot.menu_layer.menu.screen.controls["ecran_titre"].pressed.emit()
	await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	_save("titre_continuer")
	boot.title.press("nouvelle_partie")
	await _wait(0.3)
	_save("titre_confirmation")
	quit(0)


func _until(done: Callable) -> void:
	while not done.call():
		await process_frame
	for i in 3:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _save(name: String) -> void:
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
