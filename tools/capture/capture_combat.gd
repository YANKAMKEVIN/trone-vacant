extends SceneTree
## Captures de l'écran de combat pour relecture (PR). Usage :
##   godot --path . -s tools/capture/capture_combat.gd -- [--rencontre=essai_gardes] [--graphismes=haut]
##     [--sur-place] [--piste=<id>]
## Le travail est dans capture_combat_impl.gd, chargé après coup : compilé au lancement, il
## ne verrait pas encore les autoloads (Audio, Graphics…).


var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_combat_impl.gd").new()
	_impl.run(self)
