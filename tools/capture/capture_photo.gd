extends SceneTree
## Captures du mode photo pour relecture (PR), à la taille du S24 (2340 × 1080) : le menu du
## royaume avec le médaillon Photo, le mode photo et sa plaque, un filtre, la plaque cachée avec
## un cadre serré et incliné, les compagnons cachés, et l'image enregistrée elle-même.
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_photo.gd -- [--graphismes=haut] [--depart=<lieu>] [--langue=en]
## Le travail est dans capture_photo_impl.gd, chargé après coup (autoloads visibles).
## Emplacement de sauvegarde « capture » et réglages à part : rien du joueur n'est touché.

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_photo_impl.gd").new()
	_impl.run(self)
