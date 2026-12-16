extends SceneTree
## QA lisibilité : ouvre des combats 2D dans une vraie fenêtre et capture la mise en place
## (plaques, rangs), une pierre de fronde en vol, les annonces et une gerbe d'impact.
## `godot --path . --resolution 1170x540 -s tools/qa/qa_lisibilite.gd -- --combats=ch5_camp:chapitre5:camp --sortie=res://build/qa/lisibilite`


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa_lisibilite_impl.gd").new().run(self)
