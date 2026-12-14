extends SceneTree
## Vrais corps et vrais gestes : planches de contrôle des variantes squelettiques.
## godot --path . --fixed-fps 60 -s tools/capture/capture_mouvements.gd

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_mouvements_impl.gd").new()
	await _impl.run(self)
