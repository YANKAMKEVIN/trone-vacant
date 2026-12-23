extends SceneTree
## Captures d'une scène ou d'un combat joués dans une région, pour relire la mise en scène.
## Usage : godot --path . -s tools/capture/capture_recit.gd -- <étiquette> <x> <z> <scène | combat:groupe> [drapeau=valeur…]
## Résultat : build/captures/recit_<étiquette>_<n>.png (une image par réplique, ou toutes les 1,6 s de combat).

var _impl: RefCounted


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_recit_impl.gd").new()
	_impl.run(self)
