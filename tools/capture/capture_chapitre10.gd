extends SceneTree
## Vues d'ensemble des lieux du chapitre 10 (les Hautes Terres), au moment
## où l'histoire les montre, pour relecture (pas encore d'images cibles).
## « drapeaux » : la partie au moment de la vue (ennemis postés). Interface masquée. Résultat : build/captures/ch10_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre10.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "sentier_falaises", "nom": "depart", "moment": "matin", "vue": [0.0, 7.0, 31.0, 3.0, 3.0, 14.0]},
	{"lieu": "sentier_falaises", "nom": "haut", "moment": "jour", "vue": [0.0, 62.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "mbehla", "nom": "arrivee", "moment": "jour", "vue": [0.0, 4.0, 21.0, 0.0, 0.5, 1.0]},
	{"lieu": "mbehla", "nom": "haut", "moment": "jour", "vue": [0.0, 52.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "mbehla", "nom": "cour_nuit", "moment": "nuit", "vue": [2.0, 3.0, 8.0, -10.0, 2.0, -2.0]},
	{"lieu": "vallee", "nom": "descente", "moment": "soir", "vue": [0.0, 7.0, 24.0, 0.0, 1.0, 4.0]},
	{"lieu": "vallee", "nom": "haut", "moment": "jour", "vue": [0.0, 58.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "bergeries", "nom": "enclos", "moment": "nuit", "vue": [0.0, 3.0, 19.0, 2.0, 0.5, 6.0]},
	{"lieu": "bergeries", "nom": "haut", "moment": "jour", "vue": [0.0, 50.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "falaises_aigles", "nom": "montee", "moment": "jour", "vue": [0.0, 4.0, 31.0, -3.0, 2.0, 12.0]},
	{"lieu": "falaises_aigles", "nom": "haut", "moment": "jour", "vue": [0.0, 66.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "pierre_serment", "nom": "pierre", "moment": "jour", "vue": [0.0, 3.0, 18.0, 0.0, 2.0, -14.0]},
	{"lieu": "pierre_serment", "nom": "haut", "moment": "jour", "vue": [0.0, 52.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "cretes_feux", "nom": "arete", "moment": "jour", "vue": [0.0, 4.0, 31.0, 2.0, 2.0, 10.0]},
	{"lieu": "cretes_feux", "nom": "haut", "moment": "jour", "vue": [0.0, 66.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "fort_col", "nom": "porte", "moment": "jour", "vue": [0.0, 4.0, 26.0, 0.0, 1.5, 6.0]},
	{"lieu": "fort_col", "nom": "haut", "moment": "jour", "vue": [0.0, 60.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "tour_feu_signal", "nom": "terrasse", "moment": "jour", "vue": [0.0, 6.0, 12.0, 0.0, 0.0, -6.0]},
	{"lieu": "tour_mvondo", "nom": "salle", "moment": "nuit", "vue": [0.0, 4.0, 11.0, 0.0, 0.5, -8.0]},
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
		state.flags = {"prologue.fini": true, "chapitre3.fini": true, "ch4.etape": "fin",
			"recit.prologue_09_arrivee": true, "recit.prologue_09": true, "heros": "sika"}
		state.flags.merge(shot.get("drapeaux", {}), true)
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
		var path := "res://build/captures/ch10_%s_%s.png" % [shot.lieu, shot.get("nom", "vue")]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
