extends SceneTree
## Captures d'une cinématique en motion design pour relecture (PR) : une image au milieu de
## chaque tableau, une pendant un fondu, une sur le titre. Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_cinematique.gd -- [--cinematique=intro] [--langue=en]
## Images dans build/captures/cinematique_<id>_*.png. Cartons de chapitre :
## `--carton=chapitre5` (ou `--carton=tous`) : la carte en train de se tracer, tracée, puis le
## titre gravé → build/captures/carton_<chapitre>_*.png.

## Chargés à l'exécution (après les autoloads) : un script d'outil ne compile pas leurs dépendances.
var player: Control


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var id := "intro"
	var cards := PackedStringArray()
	I18n.set_language("fr")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--carton="):
			cards = arg.get_slice("=", 1).split(",")
		elif arg.begins_with("--cinematique="):
			id = arg.get_slice("=", 1)
		elif arg.begins_with("--langue="):
			I18n.set_language(arg.get_slice("=", 1))
	var layer := CanvasLayer.new()
	root.add_child(layer)
	if not cards.is_empty():
		await _cards(layer, cards)
		quit(0)
		return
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


func _cards(layer: CanvasLayer, ids: PackedStringArray) -> void:
	var cards_script: GDScript = load("res://core/cinematic/chapter_cards.gd")
	if ids == PackedStringArray(["tous"]):
		ids = PackedStringArray((cards_script.data().get("chapitres", {}) as Dictionary).keys())
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var suffix := "" if I18n.language() == I18n.SOURCE else "_" + I18n.language()
	for id in ids:
		player = load("res://game/cinematic/motion_player.gd").create(cards_script.reel(id))
		player.playing = false
		layer.add_child(player)
		var end: float = player.reel.duration()
		await _shot(2.4, "carton_%s%s_1_trajet" % [id, suffix])
		await _shot(5.0, "carton_%s%s_2_carte" % [id, suffix])
		await _shot(end - 2.0, "carton_%s%s_3_titre" % [id, suffix])
		player.queue_free()
		await process_frame


func _shot(t: float, name: String) -> void:
	player.seek(t)
	for i in 4:
		await process_frame
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
