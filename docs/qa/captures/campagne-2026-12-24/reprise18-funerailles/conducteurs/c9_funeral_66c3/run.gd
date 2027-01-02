extends SceneTree
func _init():call_deferred("run")
func run():await load("res://build/c9_funeral_66c3/impl.gd").new().run(self)
