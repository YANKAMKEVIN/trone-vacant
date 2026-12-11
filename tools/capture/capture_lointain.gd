extends SceneTree
## Le lointain des lieux du chapitre 1 (voie C, lot C1), vu à hauteur de joueur : la caméra de
## jeu (6 m derrière Kamé, plongée de 28°) et quelques vues relevées vers l'horizon. Interface
## masquée. Résultat : build/captures/lointain_<lieu>_<vue>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_lointain.gd [-- lieu…]

## Kamé posé en [x, z], tourné vers cap_deg (0 = vers -z, le nord) ; la caméra de jeu derrière
## lui à 6 m, relevée de « pitch » degrés (le pouce droit la règle entre -60 et -10).
const SHOTS: Array[Dictionary] = [
	{"lieu": "sentier_brumes", "moment": "nuit", "vue": "depart", "kame": [0.0, 26.0], "cap_deg": 0.0, "pitch": -14.0},
	{"lieu": "sentier_brumes", "moment": "jour", "vue": "depart_jour", "kame": [0.0, 26.0], "cap_deg": 0.0, "pitch": -8.0},
	{"lieu": "sentier_brumes", "moment": "jour", "vue": "vallee", "kame": [4.0, 21.0], "cap_deg": 75.0, "pitch": -12.0},
	{"lieu": "sentier_brumes", "moment": "soir", "vue": "ecole", "kame": [0.0, 7.5], "cap_deg": 0.0, "pitch": -4.0},
	{"lieu": "sentier_brumes", "moment": "nuit", "vue": "belvedere", "kame": [15.0, -19.5], "cap_deg": 70.0, "pitch": -12.0},
	{"lieu": "sentier_brumes", "moment": "jour", "vue": "parvis", "kame": [0.0, -22.0], "cap_deg": 180.0, "pitch": -16.0},
	{"lieu": "ecole_monts", "moment": "jour", "vue": "nord", "kame": [0.0, 10.0], "cap_deg": 10.0, "pitch": -12.0},
	{"lieu": "cercle_rois", "moment": "jour", "vue": "sud", "kame": [0.0, 2.0], "cap_deg": 180.0, "pitch": -16.0},
	{"lieu": "cercle_rois", "moment": "soir", "vue": "forge", "kame": [0.0, 4.0], "cap_deg": -35.0, "pitch": -10.0},
	{"lieu": "cour_armes", "moment": "matin", "vue": "est", "kame": [-4.0, 0.0], "cap_deg": -80.0, "pitch": -12.0},
	{"lieu": "foret_brumes", "moment": "jour", "vue": "ecole", "kame": [16.0, -20.0], "cap_deg": 30.0, "pitch": -8.0},
	{"lieu": "cretes", "moment": "jour", "vue": "sud", "kame": [0.0, 0.0], "cap_deg": 160.0, "pitch": -10.0},
	{"lieu": "forge_sommet", "moment": "jour", "vue": "ouest", "kame": [0.0, 0.0], "cap_deg": -110.0, "pitch": -10.0},
	{"lieu": "passe_basse", "moment": "matin", "vue": "nord", "kame": [0.0, 20.0], "cap_deg": 0.0, "pitch": -8.0},
	{"lieu": "sentier_brumes", "moment": "jour", "vue": "horizon", "kame": [0.0, 26.0], "cap_deg": 20.0, "pitch": 4.0},
	{"lieu": "ecole_monts", "moment": "soir", "vue": "horizon", "kame": [0.0, 10.0], "cap_deg": 150.0, "pitch": 4.0},
	{"lieu": "foret_brumes", "moment": "nuit", "vue": "depart", "kame": [0.0, 24.0], "cap_deg": 0.0, "pitch": -14.0},
]
## Vues du ciel (« ciel » : hauteur, recul vers le sud) : le contour du lieu, sans rectangle.
const AERIAL: Array[Dictionary] = [
	{"lieu": "sentier_brumes", "moment": "jour", "ciel": [70.0, 70.0]},
	{"lieu": "ecole_monts", "moment": "jour", "ciel": [40.0, 40.0]},
	{"lieu": "cour_armes", "moment": "jour", "ciel": [30.0, 30.0]},
	{"lieu": "cercle_rois", "moment": "jour", "ciel": [26.0, 26.0]},
	{"lieu": "foret_brumes", "moment": "jour", "ciel": [70.0, 70.0]},
]
const DISTANCE: float = 6.0
const TARGET_HEIGHT: float = 1.0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for shot in SHOTS + AERIAL:
		if not only.is_empty() and not only.has(shot.lieu):
			continue
		var state := GameState.new()
		state.place = shot.lieu
		state.moment = shot.moment
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		if shot.has("ciel"):
			var sky_cam := Camera3D.new()
			sky_cam.fov = 50.0
			place.add_child(sky_cam)
			sky_cam.global_position = Vector3(0.0, float(shot.ciel[0]), float(shot.ciel[1]))
			sky_cam.look_at(Vector3.ZERO)
			sky_cam.make_current()
			for i in 12:
				await process_frame
			var aerial := "res://build/captures/lointain_%s_ciel.png" % shot.lieu
			root.get_viewport().get_texture().get_image().save_png(aerial)
			print("Capture : ", aerial)
			place.queue_free()
			await process_frame
			continue
		var at: Array = shot.kame
		var ground: float = place.layout.ground_y(at[0], at[1])
		var target := Vector3(at[0], ground + TARGET_HEIGHT, at[1])
		var yaw := deg_to_rad(float(shot.cap_deg))
		var pitch := deg_to_rad(float(shot.pitch))
		var forward := Vector3(sin(yaw), 0.0, -cos(yaw))
		var camera := Camera3D.new()
		camera.fov = 42.0
		place.add_child(camera)
		camera.global_position = target - forward * DISTANCE * cos(pitch) - Vector3.UP * DISTANCE * sin(pitch)
		camera.look_at(target)
		camera.make_current()
		for i in 12:
			await process_frame
		var path := "res://build/captures/lointain_%s_%s.png" % [shot.lieu, shot.vue]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
