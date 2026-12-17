extends SceneTree
## Rendu distant Xvfb/Dummy ; contrôle local exclusivement headless, sans MovieWriter.
var _impl: RefCounted

func _init() -> void:
	ProjectSettings.set_setting("display/window/size/window_width_override", 1280)
	ProjectSettings.set_setting("display/window/size/window_height_override", 720)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_duel_peint_impl.gd").new()
	await _impl.run(self)
