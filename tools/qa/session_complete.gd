extends SceneTree
## Session continue : charger les classes après les autoloads du jeu.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/session_complete_impl.gd").new().run(self)
