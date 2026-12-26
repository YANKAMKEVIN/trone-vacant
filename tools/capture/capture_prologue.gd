extends SceneTree
## Captures du prologue pour relecture (PR) : quelques moments posés directement (lieu,
## drapeaux, position de Kamé), vus par une caméra libre. Résultat : build/captures/prologue_*.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_prologue.gd [-- nom…]

const SHOTS: Array[Dictionary] = [
	{"nom": "nuit_fatou", "lieu": "appartements_aube", "drapeaux": {"eclairage": "nuit", "prologue.en_cours": true},
		"kame": [0.0, 4.0], "vue": [-2.0, 2.0, 0.5, 0.3, 1.0, 3.5]},
	{"nom": "nale", "lieu": "appartements_aube", "drapeaux": {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_04": true, "recit.prologue_06": true, "recit.prologue_07": true},
		"kame": [0.0, -2.0], "vue": [2.5, 2.0, 0.5, 0.0, 1.0, -4.5], "force": "recit.prologue_07"},
	{"nom": "couloir", "lieu": "couloir_servantes", "drapeaux": {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_05": true}, "kame": [0.0, 12.5], "vue": [1.2, 3.0, 13.0, 0.0, 1.0, 0.0]},
	{"nom": "jardins", "lieu": "jardins_fleuve", "drapeaux": {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_08": false}, "kame": [0.0, 10.0], "vue": [2.5, 2.6, 11.5, 0.0, 1.0, 6.0]},
	{"nom": "porte_fleuve", "lieu": "jardins_fleuve", "drapeaux": {"eclairage": "nuit",
		"prologue.en_cours": true, "recit.prologue_08": true}, "kame": [0.0, 10.0],
		"vue": [0.0, 2.6, 5.0, 0.0, 1.4, -11.0]},
	{"nom": "cour", "lieu": "grande_cour", "drapeaux": {"eclairage": "fete",
		"prologue.en_cours": true, "recit.prologue_02": true}, "kame": [0.0, 9.0],
		"vue": [0.0, 8.0, 11.6, 0.0, 0.0, -3.0]},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for shot in SHOTS:
		if not only.is_empty() and not only.has(shot.nom):
			continue
		var state := GameState.new()
		state.place = shot.lieu
		state.position = Vector3(shot.kame[0], 0.0, shot.kame[1])
		state.flags = (shot.drapeaux as Dictionary).duplicate()
		if shot.has("force"):
			state.flags.erase(shot.force)
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		var view: Array = shot.vue
		var camera := Camera3D.new()
		camera.fov = 55.0
		place.add_child(camera)
		camera.global_position = Vector3(view[0], view[1], view[2])
		camera.look_at(Vector3(view[3], view[4], view[5]))
		camera.make_current()
		for i in 10:
			await process_frame
		var path := "res://build/captures/prologue_%s.png" % shot.nom
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
