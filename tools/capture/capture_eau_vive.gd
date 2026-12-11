extends SceneTree
## Lieux en plein air de la Source et de Kossa (lot B2 « eau vive, relief, végétation ») cadrés
## comme leur image cible (`docs/design/reference/CH3_*`, `CH4_*`), et vus de haut (« plan »,
## nord en haut, brouillard coupé). Interface masquée. Résultat : build/captures/eau_<lieu>_<vue>.png.
## Usage : xvfb-run godot --path . --rendering-driver opengl3 -s tools/capture/capture_eau_vive.gd [-- id… | plan]

## Vues : [x, y, z, cible x, cible y, cible z], hauteurs comptées depuis le sol.
const SHOTS: Array[Dictionary] = [
	{"lieu": "cour_novices", "vue": "cible", "moment": "matin", "cam": [9.0, 9.0, 14.0, -1.0, 0.0, -3.0]},
	{"lieu": "cour_novices", "vue": "canal", "moment": "matin", "cam": [-4.0, 2.4, -6.0, 4.0, 0.0, -13.5]},
	{"lieu": "bassin_source", "vue": "cible", "moment": "matin", "cam": [0.0, 2.2, 9.5, 0.0, 1.0, -4.0]},
	{"lieu": "terrasses_source", "vue": "cible", "moment": "jour", "cam": [14.0, 5.0, 12.0, -3.0, 0.0, -6.0]},
	{"lieu": "gorge_echos", "vue": "cible", "moment": "jour", "cam": [-2.0, 2.6, -4.0, 12.0, -3.0, -14.0]},
	{"lieu": "gorge_echos", "vue": "passerelle", "moment": "jour", "cam": [6.0, 1.8, -10.4, 7.0, 1.0, -17.0]},
	{"lieu": "gorge_echos", "vue": "cascade", "moment": "jour", "cam": [-6.0, 2.4, 14.0, -18.0, 2.0, 7.0]},
	{"lieu": "chemin_pelerins", "vue": "cible", "moment": "jour", "cam": [-5.0, 4.0, -24.0, 3.0, -4.0, -34.5]},
	{"lieu": "chemin_pelerins", "vue": "pont", "moment": "jour", "cam": [-1.5, 2.0, -29.5, 2.0, 1.0, -34.5]},
	{"lieu": "kossa", "vue": "cible", "moment": "jour", "cam": [-12.0, 12.0, 18.0, 2.0, 0.0, -2.0]},
	{"lieu": "digue_kossa", "vue": "cible", "moment": "jour", "cam": [-3.0, 4.5, 4.0, 2.0, 0.0, -14.0]},
	{"lieu": "cour_novices", "vue": "plan", "moment": "jour", "taille": 34.0},
	{"lieu": "terrasses_source", "vue": "plan", "moment": "jour", "taille": 38.0},
	{"lieu": "gorge_echos", "vue": "plan", "moment": "jour", "taille": 68.0},
	{"lieu": "chemin_pelerins", "vue": "plan", "moment": "jour", "taille": 74.0},
	{"lieu": "kossa", "vue": "plan", "moment": "jour", "taille": 42.0},
	{"lieu": "digue_kossa", "vue": "plan", "moment": "jour", "taille": 68.0},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for shot in SHOTS:
		if not only.is_empty() and not only.has(shot.lieu) and not only.has(shot.vue):
			continue
		var state := GameState.new()
		state.place = shot.lieu
		state.moment = shot.moment
		# Chapitres finis : aucune scène d'arrivée ne couvre la vue.
		state.flags = {"prologue.fini": true, "chapitre1.fini": true, "chapitre3.fini": true,
			"heros": "sika", "ch3.etape": "fin", "ch4.etape": "fin"}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		for body in place.find_children("*", "CharacterBody3D", true, false):
			(body as Node3D).visible = false
		var camera := Camera3D.new()
		place.add_child(camera)
		if shot.vue == "plan":
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL
			camera.size = float(shot.taille)
			camera.far = 400.0
			camera.global_position = Vector3(0.0, 80.0, 0.0)
			camera.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			for env: WorldEnvironment in place.find_children("*", "WorldEnvironment", true, false):
				env.environment = env.environment.duplicate() as Environment
				env.environment.fog_enabled = false
				env.environment.volumetric_fog_enabled = false
		else:
			var view: Array = shot.cam
			camera.fov = 60.0
			var layout: RoomLayout = place.layout
			camera.global_position = Vector3(view[0], view[1] + layout.ground_y(view[0], view[2]), view[2])
			camera.look_at(Vector3(view[3], view[4] + layout.ground_y(view[3], view[5]), view[5]))
		camera.make_current()
		for i in 12:
			await process_frame
		var path := "res://build/captures/eau_%s_%s.png" % [shot.lieu, shot.vue]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
