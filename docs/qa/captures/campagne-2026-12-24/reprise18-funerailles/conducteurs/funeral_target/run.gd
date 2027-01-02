extends SceneTree
func _init():run.call_deferred()
func run():var code=await load("res://build/funeral_target/impl.gd").new().run(self);quit(code)
