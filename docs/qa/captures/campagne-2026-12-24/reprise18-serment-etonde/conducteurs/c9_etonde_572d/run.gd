extends SceneTree
func _init():call_deferred("run")
func run():await load("res://build/c9_etonde_572d/impl.gd").new().run(self)
