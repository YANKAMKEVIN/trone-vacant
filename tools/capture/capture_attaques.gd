extends SceneTree
## Captures de la mise en scène des techniques pour relecture (PR) : chaque technique choisie
## est jouée au ralenti dans l'arène d'essai, trois images par technique, puis une planche.
##   xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/capture/capture_attaques.gd \
##     -- [--graphismes=haut] [--techniques=foudre,soin] [--sur-place]
## Le travail est dans capture_attaques_impl.gd, chargé après coup (autoloads en place).

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_attaques_impl.gd").new()
	_impl.run(self)
