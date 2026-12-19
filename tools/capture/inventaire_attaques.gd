extends SceneTree
## Charger les résolveurs après les autoloads du jeu, sans combat ni sauvegarde.
var implementation: RefCounted

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	implementation = load("res://tools/capture/inventaire_attaques_impl.gd").new()
	implementation.run(self)
