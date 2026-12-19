extends SceneTree
## Diagnostic natif : aucune fenêtre locale, aucun son.
func _init() -> void:
	_run.call_deferred()
func _run() -> void:
	await process_frame
	if OS.get_environment("DISPLAY").is_empty() or DisplayServer.get_name() == "headless":
		push_error("Diagnostic natif réservé à l'écran virtuel distant")
		quit(2)
		return
	await load("res://tools/capture/capture_throne_frames_impl.gd").new().run(self)
