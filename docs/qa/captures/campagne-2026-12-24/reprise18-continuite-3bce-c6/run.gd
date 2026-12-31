extends SceneTree
func _init():run.call_deferred()
func run():
 await process_frame
 await load("res://build/reprise18_c6_3bce/impl.gd").new().run(self)
