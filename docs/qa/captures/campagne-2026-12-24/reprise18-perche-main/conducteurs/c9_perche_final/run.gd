extends SceneTree
func _init():call_deferred("run")
func run():await load("res://build/c9_perche_final/impl.gd").new().run(self)
