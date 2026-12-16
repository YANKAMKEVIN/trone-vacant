extends SceneTree
## QA : le bot 2D joue un parcours dans une vraie fenêtre ; une capture à chaque changement de lieu,
## de réplique, de combat (voir qa3d_parcours_impl.gd).
## `godot --path . --resolution 1170x540 --disable-vsync -s tools/qa/qa3d_parcours.gd -- --bot=chapitre2 [--vitesse=3] [--max=160] [--sortie=res://build/qa/ch2]`


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa3d_parcours_impl.gd").new().run(self)
