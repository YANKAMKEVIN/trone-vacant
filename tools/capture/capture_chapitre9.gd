extends SceneTree
## Vues d'ensemble des lieux du chapitre 9 (le Grand Fleuve), au moment
## où l'histoire les montre, pour relecture (pas encore d'images cibles).
## « drapeaux » : la partie au moment de la vue (ennemis postés). Interface masquée. Résultat : build/captures/ch9_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre9.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "piste_limon", "nom": "depart", "moment": "matin", "vue": [0.0, 7.0, 31.0, 3.0, 3.0, 14.0]},
	{"lieu": "piste_limon", "nom": "haut", "moment": "jour", "vue": [0.0, 62.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "itondo", "nom": "arrivee", "moment": "jour", "vue": [0.0, 4.0, 23.0, 0.0, 0.5, 3.0]},
	{"lieu": "itondo", "nom": "haut", "moment": "jour", "vue": [0.0, 52.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "itondo", "nom": "marche_soir", "moment": "soir", "vue": [-2.0, 3.0, -2.0, -14.0, 0.5, -7.0]},
	{"lieu": "mangrove", "nom": "chenal", "moment": "jour", "vue": [0.0, 3.0, 29.0, -4.0, 0.5, 13.0]},
	{"lieu": "mangrove", "nom": "haut", "moment": "jour", "vue": [0.0, 66.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "iles_basses", "nom": "levee", "moment": "jour", "vue": [0.0, 3.0, 27.0, 3.0, 0.5, 10.0]},
	{"lieu": "iles_basses", "nom": "haut", "moment": "jour", "vue": [0.0, 60.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "gue_hippopotames", "nom": "gue", "moment": "soir", "vue": [0.0, 3.0, 27.0, 0.0, 0.5, -3.0]},
	{"lieu": "gue_hippopotames", "nom": "haut", "moment": "jour", "vue": [0.0, 62.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "ile_paletuviers", "nom": "campement", "moment": "nuit", "vue": [0.0, 3.0, 23.0, 1.0, 0.5, 10.0]},
	{"lieu": "ile_paletuviers", "nom": "haut", "moment": "jour", "vue": [0.0, 54.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "salines", "nom": "bassins", "moment": "jour", "vue": [0.0, 4.0, 21.0, 0.0, 0.0, 2.0]},
	{"lieu": "salines", "nom": "haut", "moment": "jour", "vue": [0.0, 50.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "peage_pointe", "nom": "pontons", "moment": "nuit", "vue": [0.0, 4.0, 28.0, -3.0, 0.5, 8.0]},
	{"lieu": "peage_pointe", "nom": "haut", "moment": "jour", "vue": [0.0, 64.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "vannes", "nom": "digue", "moment": "nuit", "vue": [0.0, 3.0, 29.0, 2.0, 1.0, 12.0]},
	{"lieu": "vannes", "nom": "haut", "moment": "jour", "vue": [0.0, 66.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "tour_chaine", "nom": "terrasse", "moment": "nuit", "vue": [0.0, 6.0, 12.0, 0.0, 0.0, -6.0]},
	{"lieu": "salle_peage", "nom": "salle", "moment": "nuit", "vue": [0.0, 4.0, 12.0, 0.0, 0.5, -8.0]},]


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
			"recit.prologue_09_arrivee": true, "recit.prologue_09": true, "heros": "kame"}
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
		var path := "res://build/captures/ch9_%s_%s.png" % [shot.lieu, shot.get("nom", "vue")]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
