extends SceneTree
## Captures des bandeaux réels ; exécuté uniquement par la CI sous Xvfb, audio Dummy.

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	if OS.get_environment("DISPLAY").is_empty() or DisplayServer.get_name() == "headless":
		push_error("Capture native réservée à l'écran virtuel distant")
		quit(2)
		return
	await load("res://tools/capture/capture_story_banners_impl.gd").new().run(self)
