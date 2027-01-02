extends SceneTree
func _init():run.call_deferred()
func run():
 await process_frame
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
 var sampler=load("res://build/fleuve_572d_2d_drain/sampler.gd").new();root.add_child(sampler)
 var boot=(load("res://game/deux_d/boot_2d.tscn") as PackedScene).instantiate();root.add_child(boot)
