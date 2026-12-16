extends SceneTree
## Charge le banc avec les autoloads du jeu avant de réserver un rendu natif.


func _init() -> void:
	_check.call_deferred()


func _check() -> void:
	var script := load("res://tools/capture/capture_mouvements_impl.gd") as Script
	if script == null or not script.can_instantiate():
		push_error("Le banc de capture des mouvements ne compile pas")
		quit(1)
		return
	print("Banc des mouvements : compilation réussie avec les autoloads")
	quit(0)
