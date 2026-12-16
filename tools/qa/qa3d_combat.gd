extends SceneTree
## QA : combat 2D joué au toucher réel (voir qa3d_combat_impl.gd).


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa3d_combat_impl.gd").new().run(self)
