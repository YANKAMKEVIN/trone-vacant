extends SceneTree
## Lieux du chapitre 3 (dossier 02, sanctuaire de la Source), en volumes neutres : une vue de haut
## (plan) et des vues à hauteur de joueur. Interface masquée. Résultat :
## build/captures/ch3_<lieu>_<vue>.png.
## Usage : xvfb-run godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre3.gd [-- id…]

## Vues : [x, y, z, cible x, cible y, cible z] ; « plan » = caméra orthogonale au-dessus.
const SHOTS: Array[Dictionary] = [
	{"lieu": "cour_novices", "vue": "plan", "moment": "jour", "taille": 34.0},
	{"lieu": "cour_novices", "vue": "depart", "moment": "matin", "cam": [-4.0, 2.2, 10.0, 0.0, 1.0, -8.0]},
	{"lieu": "maison_soins", "vue": "depart", "moment": "nuit", "cam": [0.0, 1.8, 8.5, 0.0, 0.8, -6.0]},
	{"lieu": "bassin_source", "vue": "depart", "moment": "matin", "cam": [0.0, 2.2, 9.5, 0.0, 1.0, -4.0]},
	{"lieu": "terrasses_source", "vue": "plan", "moment": "jour", "taille": 38.0},
	{"lieu": "terrasses_source", "vue": "depart", "moment": "jour", "cam": [13.0, 2.4, 9.0, -2.0, 1.0, -4.0]},
	{"lieu": "gorge_echos", "vue": "plan", "moment": "jour", "taille": 68.0},
	{"lieu": "gorge_echos", "vue": "depart", "moment": "jour", "cam": [0.0, 3.0, 30.0, 4.0, 0.5, 14.0]},
	{"lieu": "gorge_echos", "vue": "passerelle", "moment": "jour", "cam": [-2.0, 2.4, -6.0, 14.0, 0.0, -12.0]},
	{"lieu": "chemin_pelerins", "vue": "plan", "moment": "jour", "taille": 74.0},
	{"lieu": "chemin_pelerins", "vue": "depart", "moment": "jour", "cam": [0.0, 3.0, 32.0, 0.0, 0.0, 14.0]},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for shot in SHOTS:
		if not only.is_empty() and not only.has(shot.lieu):
			continue
		var state := GameState.new()
		state.place = shot.lieu
		state.moment = shot.moment
		# Chapitre fini : aucune scène d'arrivée ne couvre la vue.
		state.flags = {"prologue.fini": true, "chapitre1.fini": true, "heros": "sika", "ch3.etape": "fin"}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		var camera := Camera3D.new()
		place.add_child(camera)
		if shot.vue == "plan":
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL
			camera.size = float(shot.taille)
			camera.far = 400.0
			camera.global_position = Vector3(0.0, 80.0, 0.0)
			camera.rotation_degrees = Vector3(-90.0, 90.0, 0.0)
			# Brouillard coupé pour lire le plan.
			for env: WorldEnvironment in place.find_children("*", "WorldEnvironment", true, false):
				env.environment = env.environment.duplicate() as Environment
				env.environment.fog_enabled = false
				env.environment.volumetric_fog_enabled = false
		else:
			var view: Array = shot.cam
			camera.fov = 60.0
			# Hauteurs comptées depuis le sol (les lieux tracés montent et descendent).
			var eye := _ground(place.layout, view[0], view[2])
			var aim := _ground(place.layout, view[3], view[5])
			camera.global_position = Vector3(view[0], view[1] + eye, view[2])
			camera.look_at(Vector3(view[3], view[4] + aim, view[5]))
		camera.make_current()
		for i in 12:
			await process_frame
		# La carte de titre du chapitre arrive après coup : elle ne doit pas rester devant la vue.
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		for i in 2:
			await process_frame
		var path := "res://build/captures/ch3_%s_%s.png" % [shot.lieu, shot.vue]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()


## Hauteur du sol (0 avant les lieux tracés : le même script sert aux captures « avant »).
func _ground(layout: Object, x: float, z: float) -> float:
	return float(layout.call("ground_y", x, z)) if layout.has_method("ground_y") else 0.0
