extends SceneTree
## Vues d'ensemble des six lieux du chapitre 1 (Monts Voilés), peints, au moment
## où l'histoire les montre, à comparer aux images cibles (docs/design/reference/CH1_*.webp).
## « vue » : caméra libre, posée pour l'œil. Sans « vue » : caméra du jeu, derrière Kamé, telle que le
## joueur la reçoit (« kame » : sa place ; « cap_deg » : caméra tournée autour de lui ; « regard_deg » : yeux levés).
## Affiche le coût estimé au niveau moyen ([SceneStats]). Interface masquée. Résultat : build/captures/ch1_<nom>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre1.gd [-- lieu ou nom…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "sentier_brumes", "moment": "nuit", "vue": [0.0, 4.0, 30.0, 0.0, 1.0, 10.0]},
	{"nom": "sentier_brumes_joueur", "lieu": "sentier_brumes", "moment": "nuit", "kame": [0.0, 27.0], "cap_deg": 0.0, "regard_deg": -4.0},
	{"nom": "sentier_brumes_haut", "lieu": "sentier_brumes", "moment": "nuit", "kame": [4.5, -12.0], "cap_deg": 0.0, "regard_deg": -2.0},
	{"lieu": "refuge_maitres", "moment": "nuit", "vue": [0.0, 2.6, 4.4, 0.0, 0.4, -2.0]},
	{"lieu": "cour_armes", "moment": "matin", "vue": [0.0, 6.0, 11.0, 0.0, 0.5, -2.0]},
	{"nom": "cour_armes_joueur", "lieu": "cour_armes", "moment": "matin", "kame": [0.0, 7.0]},
	{"nom": "cour_armes_regard", "lieu": "cour_armes", "moment": "matin", "kame": [0.0, 7.0], "regard_deg": -4.0},
	{"nom": "cour_armes_ouest", "lieu": "cour_armes", "moment": "matin", "kame": [3.0, 0.0], "cap_deg": 90.0, "regard_deg": -4.0},
	{"nom": "cour_armes_est", "lieu": "cour_armes", "moment": "matin", "kame": [-3.0, 0.0], "cap_deg": -90.0, "regard_deg": -4.0},
	{"nom": "cour_armes_sud", "lieu": "cour_armes", "moment": "matin", "kame": [0.0, -5.0], "cap_deg": 180.0, "regard_deg": -4.0},
	{"lieu": "ecole_monts", "moment": "jour", "vue": [0.0, 7.0, 14.0, 0.0, 0.5, -4.0]},
	{"lieu": "cercle_rois", "moment": "jour", "vue": [0.0, 5.0, 8.0, 0.0, 0.3, -2.0]},
	{"nom": "ecole_monts_joueur", "lieu": "ecole_monts", "moment": "jour", "kame": [0.0, 8.0], "regard_deg": -4.0},
	{"nom": "ecole_monts_falaise", "lieu": "ecole_monts", "moment": "jour", "kame": [0.0, -8.5], "regard_deg": -4.0},
	{"nom": "ecole_monts_est", "lieu": "ecole_monts", "moment": "jour", "kame": [-2.0, -4.0], "cap_deg": -90.0, "regard_deg": -4.0},
	{"nom": "ecole_monts_sud", "lieu": "ecole_monts", "moment": "jour", "kame": [0.0, 2.0], "cap_deg": 180.0, "regard_deg": -4.0},
	{"nom": "cercle_rois_stele", "lieu": "cercle_rois", "moment": "jour", "vue": [0.8, 2.2, -2.2, 0.0, 1.7, -6.2]},
	{"nom": "cercle_rois_joueur", "lieu": "cercle_rois", "moment": "jour", "kame": [0.0, 5.0], "regard_deg": -4.0},
	{"nom": "ecole_monts_nuit", "lieu": "ecole_monts", "moment": "nuit", "kame": [0.0, 8.0], "regard_deg": -4.0},
	{"nom": "cercle_rois_nuit", "lieu": "cercle_rois", "moment": "nuit", "kame": [0.0, 5.0], "regard_deg": -4.0},
	{"nom": "cercle_rois_est", "lieu": "cercle_rois", "moment": "jour", "kame": [-1.0, 0.0], "cap_deg": -60.0, "regard_deg": -4.0},
	{"lieu": "foret_brumes", "moment": "nuit", "vue": [0.0, 3.5, 24.0, 0.0, 1.0, 6.0]},
	{"nom": "foret_brumes_joueur", "lieu": "foret_brumes", "moment": "nuit", "kame": [0.0, 20.0], "regard_deg": -4.0},
	{"nom": "foret_brumes_fond", "lieu": "foret_brumes", "moment": "nuit", "kame": [1.5, -8.0], "regard_deg": -4.0},
	{"nom": "pin_gros_plan", "lieu": "cercle_rois", "moment": "jour", "vue": [-1.2, 2.6, -1.4, -6.8, 2.9, -6.6]},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for shot in SHOTS:
		var title: String = shot.get("nom", shot.lieu)
		if not only.is_empty() and not only.has(shot.lieu) and not only.has(title):
			continue
		# Rien n'est dessiné pendant l'attente (rendu logiciel lent) : seules les dernières images comptent.
		RenderingServer.render_loop_enabled = false
		var state := GameState.new()
		state.place = shot.lieu
		state.moment = shot.moment
		# Chapitre fini : aucune scène d'arrivée ne couvre la vue.
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		if shot.has("kame"):
			state.position = Vector3(shot.kame[0], 0.0, shot.kame[1])
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		var graphics := root.get_node("Graphics")
		graphics.apply("moyen")
		graphics.apply_to_scene(place)
		print(title, " moyen : ", load("res://game/debug/scene_stats.gd").collect(place))
		graphics.apply("haut")
		graphics.apply_to_scene(place)
		for i in 40:
			await physics_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		if shot.has("vue"):
			_free_camera(place, shot.vue)
		else:
			await _play_camera(place, shot)
		for i in 20:
			await physics_frame
		# La carte de titre du chapitre arrive après coup : elle ne doit pas rester devant la vue.
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		RenderingServer.render_loop_enabled = true
		for i in 6:
			await process_frame
		var path := "res://build/captures/ch1_%s.png" % title
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()


static func _free_camera(place: Node, view: Array) -> void:
	var camera := Camera3D.new()
	camera.fov = 60.0
	place.add_child(camera)
	camera.global_position = Vector3(view[0], view[1], view[2])
	camera.look_at(Vector3(view[3], view[4], view[5]))
	camera.make_current()


static func _play_camera(place: Node, shot: Dictionary) -> void:
	var rig: Node3D = place.camera_rig
	rig.rotate_by(deg_to_rad(float(shot.get("cap_deg", 0.0))))
	if shot.has("regard_deg"):
		rig.tilt_by(deg_to_rad(float(shot.regard_deg)) - rig.pitch)
	for i in 20:
		await place.get_tree().physics_frame
