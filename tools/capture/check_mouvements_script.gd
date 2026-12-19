extends SceneTree
## Charge le banc avec les autoloads du jeu avant de réserver un rendu natif.


func _init() -> void:
	_check.call_deferred()


func _check() -> void:
	for path: String in ["capture_mouvements_impl.gd", "capture_duel_vivant_impl.gd",
			"capture_projection_lance_impl.gd"]:
		var script := load("res://tools/capture/" + path) as Script
		if script == null or not script.can_instantiate():
			push_error("Le banc de capture ne compile pas : " + path)
			quit(1)
			return
	print("Banc des mouvements : compilation réussie avec les autoloads")
	quit(0)
