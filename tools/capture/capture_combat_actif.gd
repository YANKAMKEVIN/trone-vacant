extends SceneTree
## Captures du timing offensif et des enchaînements défensifs au ratio S24.

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_combat_actif_impl.gd").new()
	await _impl.run(self)
