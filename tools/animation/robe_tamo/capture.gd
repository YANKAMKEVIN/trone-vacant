extends SceneTree
func _init():run.call_deferred()
func run():
 await process_frame
 await load("res://tools/animation/robe_tamo/capture_impl.gd").new().run(self)
