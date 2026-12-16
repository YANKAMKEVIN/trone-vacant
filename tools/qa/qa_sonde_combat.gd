extends SceneTree
## QA : sonde d'un combat 2D (maillages visibles, pierre de fronde en vol, avec et sans éclairage).
## `godot --path . --resolution 1170x540 -s tools/qa/qa_sonde_combat.gd -- --depart=chapitre14_breche --combat=breche`


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa_sonde_combat_impl.gd").new().run(self)
