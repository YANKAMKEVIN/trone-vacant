extends SceneTree
## Capture d'un lieu du jeu 2D, au ratio du S24 :
## `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080
## -s tools/capture/capture_2d.gd -- --depart=prologue [--lieu=id] [--drapeaux=a:b,c] [--heros=x,y] [--moment=matin|jour|soir|nuit] [--sans-recit] [--sortie=…]`.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/capture/capture_2d_impl.gd").new().run(self)
