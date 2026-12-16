extends SceneTree
## QA : le bot 2D joue un parcours dans une vraie fenêtre ; une capture à chaque changement de lieu,
## de réplique, de combat (voir qa_parcours_impl.gd).
## `godot --path . --resolution 1170x540 --disable-vsync -s tools/qa/qa_parcours.gd -- --bot=chapitre2 [--vitesse=3] [--max=160] [--sortie=res://build/qa/ch2]`
## `--dialogues` : le bot s'arrête sur chaque réplique (boîte écrite, portrait entré) pour la capturer.
## `--duree=<s de jeu>` (1500), `--pas-combat=<s réelles>` (6) : limite du parcours et cadence en combat.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/qa/qa_parcours_impl.gd").new().run(self)
