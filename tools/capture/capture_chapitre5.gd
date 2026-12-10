extends SceneTree
## Vues d'ensemble des lieux du chapitre 5 (les Hautes Savanes), au moment
## où l'histoire les montre, pour relecture (pas encore d'images cibles).
## Interface masquée. Résultat : build/captures/ch5_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre5.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "col_des_vents", "nom": "haut", "moment": "matin", "vue": [0.0, 11.0, 34.0, 0.0, 3.0, 10.0]},
	{"lieu": "col_des_vents", "nom": "plan", "moment": "matin", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "kelenga", "nom": "arrivee", "moment": "jour", "vue": [0.0, 5.0, 21.0, 0.0, 1.0, 0.0]},
	{"lieu": "kelenga", "nom": "plan", "moment": "jour", "vue": [0.0, 42.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "piste_termitieres", "nom": "entree", "moment": "jour", "vue": [0.0, 4.5, -33.0, 0.0, 0.5, -12.0]},
	{"lieu": "piste_termitieres", "nom": "plan", "moment": "jour", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "camp_deserteurs", "nom": "entree", "moment": "soir", "vue": [0.0, 4.5, 15.0, 0.0, 0.5, -4.0]},
	{"lieu": "falaises_vent", "nom": "entree", "moment": "jour", "vue": [34.0, 5.0, 0.0, 10.0, 2.0, 0.0]},
	{"lieu": "falaises_vent", "nom": "plan", "moment": "jour", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "abords_grenier", "nom": "cour", "moment": "nuit", "vue": [0.0, 5.0, 16.0, 0.0, 1.5, -10.0]},
	{"lieu": "grand_grenier", "nom": "salle", "moment": "nuit", "vue": [3.0, 3.6, 12.4, 0.0, 0.8, -6.0]},
	{"lieu": "toit_tour", "nom": "toit", "moment": "nuit", "vue": [0.0, 5.0, 11.0, 0.0, 0.8, -6.0]},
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
		state.flags = {"prologue.fini": true, "chapitre4.fini": true, "heros": "kame", "ch5.etape": "col"}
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
		var path := "res://build/captures/ch5_%s_%s.png" % [shot.lieu, shot.get("nom", "vue")]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
