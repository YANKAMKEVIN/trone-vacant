extends SceneTree
func _init():go.call_deferred()
func go():quit(await load("res://build/etonde_target/impl.gd").new().run(self))
