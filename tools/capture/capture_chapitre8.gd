extends SceneTree
## Vues d'ensemble des lieux du chapitre 8 (la Forêt des Racines), au moment
## où l'histoire les montre, pour relecture (pas encore d'images cibles).
## Interface masquée. Résultat : build/captures/ch8_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre8.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "lisiere", "nom": "oree", "moment": "jour", "vue": [0.0, 4.5, 34.0, 0.0, 1.5, 14.0]},
	{"lieu": "lisiere", "nom": "plan", "moment": "jour", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "ekok", "nom": "arrivee", "moment": "jour", "vue": [0.0, 5.0, 21.0, 0.0, 1.0, 0.0]},
	{"lieu": "ekok", "nom": "plan", "moment": "jour", "vue": [0.0, 42.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "couvert", "nom": "entree", "moment": "jour", "vue": [-34.0, 4.5, 0.0, -12.0, 1.0, 0.0]},
	{"lieu": "couvert", "nom": "plan", "moment": "jour", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "camp_rebelle", "nom": "entree", "moment": "soir", "vue": [0.0, 4.5, 15.0, 0.0, 0.5, -4.0]},
	{"lieu": "vieux_fromager", "nom": "arbre", "moment": "jour", "vue": [0.0, 4.0, 18.5, 0.0, 3.0, -6.0]},
	{"lieu": "ravin_rouge", "nom": "haut", "moment": "jour", "vue": [34.0, 9.0, 0.0, 10.0, 3.0, 0.0]},
	{"lieu": "ravin_rouge", "nom": "plan", "moment": "jour", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "montee", "nom": "bas", "moment": "soir", "vue": [0.0, 4.5, 34.0, 0.0, 3.0, 10.0]},
	{"lieu": "montee", "nom": "plan", "moment": "soir", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "bois_sacre", "nom": "cercle", "moment": "soir", "vue": [0.0, 4.5, 15.0, 0.0, 1.5, -6.0]},
	{"lieu": "clairiere_armes", "nom": "aire", "moment": "matin", "vue": [0.0, 4.5, 16.0, 0.0, 1.0, -6.0]},
	{"lieu": "lisiere_brulee", "nom": "champ", "moment": "soir", "vue": [0.0, 4.5, 16.0, 0.0, 1.0, -4.0]},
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
		state.flags = {"prologue.fini": true, "chapitre7.fini": true, "heros": "sika", "ch8.etape": "lisiere"}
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
		var path := "res://build/captures/ch8_%s_%s.png" % [shot.lieu, shot.get("nom", "vue")]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
