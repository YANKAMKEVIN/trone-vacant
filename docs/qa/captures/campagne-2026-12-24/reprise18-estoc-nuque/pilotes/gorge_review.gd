extends SceneTree
func _init(): run.call_deferred()
func run():
 await process_frame
 await load("res://build/reference/gorge_review_impl.gd").new().run(self)
