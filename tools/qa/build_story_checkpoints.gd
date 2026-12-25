extends SceneTree
## Compiler les reprises des versions publiées depuis leurs sources canoniques, sans traduction.
func _init() -> void: run.call_deferred()
func run() -> void:
 await process_frame
 await load("res://tools/qa/build_story_checkpoints_impl.gd").new().run(self)
