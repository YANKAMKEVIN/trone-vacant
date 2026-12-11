extends SceneTree
## Captures d'une cinématique en motion design pour relecture (PR) : une image au milieu de
## chaque tableau, une pendant un fondu, une sur le titre. Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_cinematique.gd -- [--cinematique=intro] [--langue=en]
## Images dans build/captures/cinematique_<id>_*.png.

## Chargés à l'exécution (après les autoloads) : un script d'outil ne compile pas leurs dépendances.
var player: Control


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var id := "intro"
	I18n.set_language("fr")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cinematique="):
			id = arg.get_slice("=", 1)
		elif arg.begins_with("--langue="):
			I18n.set_language(arg.get_slice("=", 1))
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var reel_script: GDScript = load("res://core/cinematic/motion_reel.gd")
	player = load("res://game/cinematic/motion_player.gd").create(reel_script.load_reel(id))
	player.playing = false
	layer.add_child(player)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var reel: RefCounted = player.reel
	var suffix := "" if I18n.language() == I18n.SOURCE else "_" + I18n.language()
	for i in reel.shots.size():
		await _shot(reel.starts[i] + reel.shot_duration(reel.shots[i]) * 0.62,
			"cinematique_%s%s_%02d_%s" % [id, suffix, i + 1, str(reel.shots[i].get("id", i))])
	if reel.shots.size() > 1:
		await _shot(reel.starts[1] + reel.fade_s * 0.5, "cinematique_%s%s_fondu" % [id, suffix])
	await _shot(reel.starts[0] + 1.1, "cinematique_%s%s_mots" % [id, suffix])
	await _shot(reel.shots_end() + 2.6, "cinematique_%s%s_titre" % [id, suffix])
	player.reveal_skip()
	await _shot(reel.starts[0] + 6.0, "cinematique_%s%s_passer" % [id, suffix])
	quit(0)


func _shot(t: float, name: String) -> void:
	player.seek(t)
	for i in 4:
		await process_frame
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
