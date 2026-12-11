extends SceneTree
## Captures d'un coup ennemi en plusieurs temps (voie A, lot A3) : feinte, coups parés, onde au
## sol sautée, mots PARÉ / PARFAIT / SAUTÉ. Le bot défend pile à chaque impact.
##   xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/capture/capture_partition.gd \
##     -- [--technique=art_du_palais] [--rencontre=essai_gardes]
## Le travail est dans capture_partition_impl.gd, chargé après coup (autoloads en place).

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_partition_impl.gd").new()
	_impl.run(self)
