extends SceneTree
## Le ciel peint (docs/tech/ciel.md) vu à hauteur de joueur : la caméra derrière Kamé, relevée
## vers l'horizon, dans quelques lieux de chaque région et à chaque moment. Interface masquée.
## Résultat : build/captures/ciel_<lieu>_<moment>[_<cap>[_<pitch>]].png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_ciel.gd
##   [-- lieu:moment[:cap_deg[:pitch]] …]

const DEFAULT: Array[String] = [
	"piste_termitieres:jour:0", "piste_termitieres:soir:270", "cour_armes:matin:-80",
	"ecole_monts:nuit:200", "kelenga:jour:90", "kossa:soir:300", "mbanda:jour:0",
	"sombe:soir:0", "ekok:jour:0", "itondo:soir:300", "mbehla:nuit:210", "gue_deux_rives:matin:60",
]
const DISTANCE: float = 6.0
const TARGET_HEIGHT: float = 1.0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var shots: Array = OS.get_cmdline_user_args()
	if shots.is_empty():
		shots = DEFAULT
	for spec: String in shots:
		var parts := spec.split(":")
		var state := GameState.new()
		state.place = parts[0]
		state.moment = parts[1] if parts.size() > 1 else "jour"
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		var target: Vector3 = place.player.global_position + Vector3.UP * TARGET_HEIGHT
		var yaw := deg_to_rad(float(parts[2]) if parts.size() > 2 else 0.0)
		var pitch := deg_to_rad(float(parts[3]) if parts.size() > 3 else -4.0)
		var forward := Vector3(sin(yaw), 0.0, -cos(yaw))
		var camera := Camera3D.new()
		camera.fov = 50.0
		place.add_child(camera)
		camera.global_position = target - forward * DISTANCE * cos(pitch) - Vector3.UP * DISTANCE * sin(pitch)
		camera.look_at(target)
		camera.make_current()
		for i in 12:
			await process_frame
		var path := "res://build/captures/ciel_%s.png" % spec.replace(":", "_")
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
