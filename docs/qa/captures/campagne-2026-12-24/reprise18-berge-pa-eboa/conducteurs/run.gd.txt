extends SceneTree
func _init():run.call_deferred()
func run():var code=await load("res://build/rive_target/impl.gd").new().run(self);quit(code)
