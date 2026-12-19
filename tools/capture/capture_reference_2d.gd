extends SceneTree
## Banc du combat peint, chargé après les autoloads ; headless --controle ou rendu sous Xvfb.

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_reference_2d_impl.gd").new()
	await _impl.run(self)
