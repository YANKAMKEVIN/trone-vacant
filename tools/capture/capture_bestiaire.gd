extends SceneTree
## Captures du Bestiaire pour relecture (PR), à la taille du S24 : une bête étudiée (modèle 3D
## qui tourne), une bête seulement vue, une entrée inconnue, les Hommes d'armes, la faune.
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_bestiaire.gd -- [--langue=en]
## Le travail est dans capture_bestiaire_impl.gd, chargé après coup (autoloads visibles).
## Aucune partie n'est lue ni écrite : l'état est fabriqué ici.


var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_bestiaire_impl.gd").new()
	_impl.run(self)
