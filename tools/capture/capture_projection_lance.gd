extends SceneTree
var impl: RefCounted
func _init() -> void:
	ProjectSettings.set_setting("display/window/size/window_width_override", 1280)
	ProjectSettings.set_setting("display/window/size/window_height_override", 720)
	_run.call_deferred()
func _run() -> void:
	await process_frame
	if "--fenetre" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		quit()
		return
	impl = load("res://tools/capture/capture_projection_lance_impl.gd").new()
	await impl.run(self)
