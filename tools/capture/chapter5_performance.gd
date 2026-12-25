extends SceneTree
## Film muet natif des prises, uniquement sous Xvfb distant ; --controle : répétition headless.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/capture/chapter5_performance_impl.gd").new().run(self)
