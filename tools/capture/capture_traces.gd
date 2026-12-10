extends SceneTree
## Tracés des routes ([TrailLayout], `docs/tech/traces.md`) : pour chaque lieu, une vue de haut
## (plan, de jour pour la lisibilité) et des vues à hauteur de joueur, au moment où l'histoire
## les montre. Interface masquée. Résultat : build/captures/trace_<lieu>_<vue>.png.
## Usage : xvfb-run godot --path . --rendering-driver opengl3 -s tools/capture/capture_traces.gd [-- id…]

## Vues : [x, y, z, cible x, cible y, cible z] ; « plan » = caméra orthogonale au-dessus.
const SHOTS: Array[Dictionary] = [
	{"lieu": "sentier_brumes", "vue": "plan", "moment": "jour", "taille": 72.0},
	{"lieu": "sentier_brumes", "vue": "depart", "moment": "nuit", "cam": [0.0, 3.0, 30.5, 5.0, 1.0, 18.0]},
	{"lieu": "sentier_brumes", "vue": "pont", "moment": "nuit", "cam": [-6.0, 2.2, 2.5, -17.0, 0.5, -1.0]},
	{"lieu": "sentier_brumes", "vue": "lacets", "moment": "nuit", "cam": [6.5, 3.0, 13.0, -6.0, 0.0, 2.0]},
	{"lieu": "sentier_brumes", "vue": "haut", "moment": "nuit", "cam": [5.0, 2.2, -14.0, 0.0, 1.5, -27.0]},
	{"lieu": "sentier_brumes", "vue": "belvedere", "moment": "nuit", "cam": [11.5, 2.4, -15.0, 34.0, -6.0, -26.0]},
	{"lieu": "foret_brumes", "vue": "plan", "moment": "jour", "taille": 62.0},
	{"lieu": "foret_brumes", "vue": "depart", "moment": "nuit", "cam": [0.0, 3.5, 26.0, 0.0, 1.0, 8.0]},
	{"lieu": "foret_brumes", "vue": "fourche", "moment": "jour", "cam": [2.0, 3.0, 6.0, -4.0, 0.5, -6.0]},
	{"lieu": "foret_brumes", "vue": "clairiere", "moment": "jour", "cam": [-1.0, 3.0, -6.0, 3.0, 0.5, -20.0]},
	{"lieu": "foret_fleuve", "vue": "plan", "moment": "", "taille": 46.0},
	{"lieu": "foret_fleuve", "vue": "depart", "moment": "", "cam": [-1.5, 2.6, 18.5, -3.0, 0.3, 4.0]},
	{"lieu": "cretes", "vue": "plan", "moment": "jour", "taille": 76.0},
	{"lieu": "cretes", "vue": "depart", "moment": "jour", "cam": [0.0, 3.0, 31.0, 2.0, 1.0, 14.0]},
	{"lieu": "cretes", "vue": "pont", "moment": "jour", "cam": [-4.0, 2.4, 0.5, -16.0, 0.5, -4.0]},
	{"lieu": "cretes", "vue": "sommet", "moment": "jour", "cam": [5.5, 2.6, -15.0, 0.0, 1.0, -28.0]},
	{"lieu": "forge_sommet", "vue": "plan", "moment": "jour", "taille": 76.0},
	{"lieu": "forge_sommet", "vue": "depart", "moment": "jour", "cam": [0.0, 3.0, 31.0, 0.0, 1.0, 12.0]},
	{"lieu": "forge_sommet", "vue": "carrefour", "moment": "jour", "cam": [1.5, 3.0, 9.0, -10.0, -1.0, -6.0]},
	{"lieu": "forge_sommet", "vue": "forge", "moment": "jour", "cam": [1.5, 2.6, -12.0, 0.0, 1.0, -27.0]},
	{"lieu": "passe_basse", "vue": "plan", "moment": "jour", "taille": 76.0},
	{"lieu": "passe_basse", "vue": "depart", "moment": "matin", "cam": [0.0, 3.0, -31.0, 2.0, -1.0, -12.0]},
	{"lieu": "passe_basse", "vue": "postes", "moment": "matin", "cam": [-2.0, 3.0, -12.0, 2.0, -1.0, 8.0]},
	{"lieu": "passe_basse", "vue": "arene", "moment": "matin", "cam": [4.0, 3.0, 16.0, 0.0, 0.0, 28.0]},
	{"lieu": "passe_basse", "vue": "belvedere", "moment": "matin", "cam": [-13.0, 2.4, 15.0, 0.0, 6.0, -32.0]},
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
		# Chapitre fini : aucune scène d'arrivée ne couvre la vue ; prologue fini pour la forêt.
		state.flags = {"prologue.fini": true, "ch1.etape": "fin", "ch1.fini": true}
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
		var path := "res://build/captures/trace_%s_%s.png" % [shot.lieu, shot.vue]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()


## Hauteur du sol (0 avant les lieux tracés : le même script sert aux captures « avant »).
func _ground(layout: Object, x: float, z: float) -> float:
	return float(layout.call("ground_y", x, z)) if layout.has_method("ground_y") else 0.0
