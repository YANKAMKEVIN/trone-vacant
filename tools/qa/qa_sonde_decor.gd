extends SceneTree
## QA : sonde d'un décor 2D, une capture avec tout, puis une par couche cachée (taches, voiles).
## `godot --path . --resolution 1170x540 -s tools/qa/qa_sonde_decor.gd -- --depart=chapitre10 --lieu=mbehla`


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa_sonde_decor_impl.gd").new().run(self)
