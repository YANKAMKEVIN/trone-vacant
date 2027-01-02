extends SceneTree
func _init():run.call_deferred()
func run():
 await process_frame
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
 var cleaner=load("res://build/fleuve_f58b_2d_drain/cleaner.gd").new();cleaner.name="QACleaner";root.add_child(cleaner)
 var sampler=load("res://build/fleuve_f58b_2d_drain/sampler.gd").new();sampler.name="QASampler";root.add_child(sampler)
 var boot=load("res://build/fleuve_f58b_2d_drain/boot_clean.gd").new();root.add_child(boot)
