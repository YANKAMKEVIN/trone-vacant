extends SceneTree
## Neuf plans de dialogue réels, uniquement sous écran virtuel distant.

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	if OS.get_environment("DISPLAY").is_empty() or DisplayServer.get_name() == "headless":
		push_error("Capture native réservée à l'écran virtuel distant")
		quit(2)
		return
	await load("res://tools/capture/capture_dialogue_frames_impl.gd").new().run(self)
