extends SceneTree
## Aucun appel graphique local : --headless --controle, ou Xvfb/Dummy pour le film.
var _impl: RefCounted

func _init() -> void:
	# MovieWriter lit ces valeurs à l'initialisation, pas l'argument --resolution.
	# Elles doivent correspondre à la fenêtre et aux PNG, sinon il recadre le HUD.
	var detail := "--apercu-cour" in OS.get_cmdline_user_args()
	ProjectSettings.set_setting("display/window/size/window_width_override", 1920 if detail else 1280)
	ProjectSettings.set_setting("display/window/size/window_height_override", 1080 if detail else 720)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	if "--fenetre" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		quit()
		return
	_impl = load("res://tools/capture/capture_duel_vivant_impl.gd").new()
	await _impl.run(self)
