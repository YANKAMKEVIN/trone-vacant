extends SceneTree
## Vues d'ensemble des six lieux du chapitre 1 (Monts Voilés), peints, au moment
## où l'histoire les montre, à comparer aux images cibles (docs/design/reference/CH1_*.webp).
## Interface masquée. Résultat : build/captures/ch1_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre1.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "sentier_brumes", "moment": "nuit", "vue": [0.0, 4.0, 30.0, 0.0, 1.0, 10.0]},
	{"lieu": "refuge_maitres", "moment": "nuit", "vue": [0.0, 2.6, 4.4, 0.0, 0.4, -2.0]},
	{"lieu": "cour_armes", "moment": "matin", "vue": [0.0, 6.0, 11.0, 0.0, 0.5, -2.0]},
	{"lieu": "ecole_monts", "moment": "jour", "vue": [0.0, 7.0, 14.0, 0.0, 0.5, -4.0]},
	{"lieu": "cercle_rois", "moment": "jour", "vue": [0.0, 5.0, 8.0, 0.0, 0.3, -2.0]},
	{"lieu": "foret_brumes", "moment": "nuit", "vue": [0.0, 3.5, 24.0, 0.0, 1.0, 6.0]},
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
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		var view: Array = shot.vue
		var camera := Camera3D.new()
		camera.fov = 60.0
		place.add_child(camera)
		camera.global_position = Vector3(view[0], view[1], view[2])
		camera.look_at(Vector3(view[3], view[4], view[5]))
		camera.make_current()
		for i in 12:
			await process_frame
		# La carte de titre du chapitre arrive après coup : elle ne doit pas rester devant la vue.
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		for i in 2:
			await process_frame
		var path := "res://build/captures/ch1_%s.png" % shot.lieu
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
