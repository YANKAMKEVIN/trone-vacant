extends SceneTree
## Vues d'ensemble des lieux du chapitre 6 (les Lacs de Brume), au moment
## où l'histoire les montre, pour relecture (pas encore d'images cibles).
## « drapeaux » : la partie au moment de la vue (ennemis postés). Interface masquée. Résultat : build/captures/ch6_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre6.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "chenal_roseaux", "nom": "accostage", "moment": "matin", "vue": [0.0, 3.0, 28.0, -3.0, 0.3, 12.0]},
	{"lieu": "chenal_roseaux", "nom": "haut", "moment": "jour", "vue": [0.0, 62.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "mbanda", "nom": "arrivee", "moment": "jour", "vue": [0.0, 4.0, 22.0, 0.0, 0.5, 2.0]},
	{"lieu": "mbanda", "nom": "ponton", "moment": "soir", "vue": [-2.0, 3.0, -2.0, -17.0, 0.5, -6.0]},
	{"lieu": "mbanda", "nom": "haut", "moment": "jour", "vue": [0.0, 52.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "rizieres_terrasses", "nom": "montee", "moment": "jour", "vue": [0.0, 3.0, 29.0, 4.0, 1.0, 12.0]},
	{"lieu": "rizieres_terrasses", "nom": "haut", "moment": "jour", "vue": [0.0, 66.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "ilot_pecheurs", "nom": "roseaux", "moment": "nuit", "vue": [2.0, 3.0, 22.0, -5.0, 0.5, 8.0]},
	{"lieu": "ilot_pecheurs", "nom": "haut", "moment": "jour", "vue": [0.0, 58.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "puits_eteints", "nom": "colonnes", "moment": "nuit", "vue": [0.0, 3.0, 26.0, 0.0, 1.0, 4.0]},
	{"lieu": "puits_eteints", "nom": "haut", "moment": "jour", "vue": [0.0, 62.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "grand_puits", "nom": "plage", "moment": "matin", "vue": [0.0, 3.5, 28.0, 1.0, 1.0, 6.0]},
	{"lieu": "grand_puits", "nom": "haut", "moment": "jour", "vue": [0.0, 64.0, 6.0, 0.0, 0.0, 0.0]},
	{"lieu": "colonne_puits", "nom": "pied", "moment": "jour", "vue": [0.0, 3.0, 26.0, 2.0, 4.0, 4.0]},
	{"lieu": "colonne_puits", "nom": "sommet", "moment": "jour", "vue": [2.0, 9.6, -12.0, -2.0, 6.4, -24.0]},
	{"lieu": "colonne_puits", "nom": "haut", "moment": "jour", "vue": [0.0, 62.0, 6.0, 0.0, 0.0, 0.0]},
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
		var path := "res://build/captures/ch6_%s_%s.png" % [shot.lieu, shot.get("nom", "vue")]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
