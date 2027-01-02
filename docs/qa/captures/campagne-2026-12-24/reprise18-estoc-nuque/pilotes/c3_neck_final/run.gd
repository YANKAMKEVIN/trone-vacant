extends SceneTree
func _init():call_deferred("run")
func run():await load("res://build/c3_neck_final/impl.gd").new().run(self)
