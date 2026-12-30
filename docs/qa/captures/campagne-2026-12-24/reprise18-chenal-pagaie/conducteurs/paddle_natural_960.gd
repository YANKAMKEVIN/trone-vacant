extends SceneTree
func _init():run.call_deferred()
func run():
 await process_frame
 await load("res://build/reprise18/paddle_natural_960_impl.gd").new().run(self)
