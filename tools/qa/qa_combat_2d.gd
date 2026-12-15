extends SceneTree
## QA : combat 2D joué au toucher réel (voir qa_combat_2d_impl.gd).


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa_combat_2d_impl.gd").new().run(self)
