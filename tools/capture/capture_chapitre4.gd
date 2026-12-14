extends SceneTree
## Vues d'ensemble des lieux du chapitre 4 (la Source et Kossa), au moment
## où l'histoire les montre, pour relecture (pas encore d'images cibles).
## « drapeaux » : la partie au moment de la vue (ennemis postés). Interface masquée. Résultat : build/captures/ch4_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre4.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "kossa", "nom": "arrivee", "moment": "jour", "vue": [0.0, 5.0, 19.0, 0.0, 0.5, 0.0]},
	{"lieu": "kossa", "nom": "place", "moment": "jour", "vue": [8.0, 4.0, -4.0, -4.0, 0.5, 4.0]},
	{"lieu": "kossa", "nom": "haut", "moment": "jour", "vue": [0.0, 34.0, 8.0, 0.0, 0.0, 0.0]},
	{"lieu": "digue_kossa", "nom": "depart", "moment": "jour", "vue": [0.0, 3.5, 30.0, 3.0, 0.5, 12.0]},
	{"lieu": "digue_kossa", "nom": "roseaux", "moment": "jour", "vue": [2.0, 3.0, 8.0, 4.0, 0.0, -6.0]},
	{"lieu": "digue_kossa", "nom": "breche", "moment": "jour", "vue": [1.0, 3.5, -12.0, 0.0, 0.5, -28.0]},
	{"lieu": "digue_kossa", "nom": "haut", "moment": "jour", "vue": [0.0, 60.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "chambre_aya", "nom": "vue", "moment": "nuit", "vue": [0.0, 2.2, 3.2, 0.6, 0.4, -2.6]},
	{"lieu": "portes_veilleuses", "nom": "pierre", "moment": "soir", "vue": [0.6, 2.4, 7.0, 4.4, 0.2, 3.0]},
	{"lieu": "gorge_echos", "nom": "meute", "moment": "matin", "vue": [0.5, 3.5, 2.0, 4.0, -1.0, 11.5],
		"drapeaux": {"ch4.etape": "gorge"}},
	{"lieu": "chemin_pelerins", "nom": "siege_haut", "moment": "matin", "vue": [1.0, 4.0, 27.0, -0.2, -1.4, 15.0],
		"drapeaux": {"ch4.etape": "siege"}},
	{"lieu": "chemin_pelerins", "nom": "siege_milieu", "moment": "matin", "vue": [0.0, 2.5, 10.0, 4.6, -3.7, 0.0],
		"drapeaux": {"ch4.etape": "siege"}},
	{"lieu": "chemin_pelerins", "nom": "haut", "moment": "matin", "vue": [0.0, 70.0, 6.0, 0.0, 0.0, 0.0]},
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
			"recit.prologue_09_arrivee": true, "recit.prologue_09": true}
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
		# La carte de titre du chapitre arrive après coup : elle ne doit pas rester devant la vue.
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		for i in 2:
			await process_frame
		var path := "res://build/captures/ch4_%s_%s.png" % [shot.lieu, shot.get("nom", "vue")]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
