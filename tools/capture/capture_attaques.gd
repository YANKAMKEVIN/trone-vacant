extends SceneTree
## Captures de la mise en scène des techniques pour relecture (PR) : chaque technique choisie
## est jouée dans l'arène d'essai (ou sur place, dans la salle du trône), trois images chacune.
##   xvfb-run -a godot --path . --fixed-fps 60 -s tools/capture/capture_attaques.gd \
##     -- [--graphismes=haut] [--techniques=foudre,soin] [--jumeaux] [--adultes] [--sur-place] [--sans-hud]
## --vitesse=1|1.5|2 : vitesse réelle du corps, des gestes et des effets.
## --jumeaux : toutes les attaques de Kamé et d'Alma ; planches : tools/planche_attaques.sh.
## Le travail est dans capture_attaques_impl.gd, chargé après coup (autoloads en place).

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_attaques_impl.gd").new()
	_impl.run(self)
