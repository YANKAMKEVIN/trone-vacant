extends SceneTree
## Charge le banc après les autoloads, sans importer les classes du jeu trop tôt.

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_impacts_impl.gd").new()
	await _impl.run(self)
