extends SceneTree
## Aucun appel graphique local : --headless --controle, ou Xvfb/Dummy pour le film.
var _impl: RefCounted

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	_impl = load("res://tools/capture/capture_duel_vivant_impl.gd").new()
	await _impl.run(self)
