extends SceneTree
## Vues d'ensemble des six lieux du prologue, cadrées comme leurs images cibles
## (docs/design/reference/PROLOGUE_*.webp), pour relecture. Interface masquée.
## Résultat : build/captures/lieu_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_lieux.gd [-- id…]

const SHOTS: Array[Dictionary] = [
	{"lieu": "appartements_aube", "eclairage": "fete", "vue": [0.0, 3.3, 6.6, 0.0, 0.8, -4.0]},
	{"lieu": "grande_cour", "eclairage": "fete", "vue": [0.0, 7.5, 11.6, 0.0, 1.0, -6.0]},
	{"lieu": "couloir_servantes", "eclairage": "nuit", "vue": [0.0, 3.1, 13.6, 0.0, 0.4, 2.0]},
	{"lieu": "jardins_fleuve", "eclairage": "nuit", "vue": [0.0, 6.0, 11.8, 0.0, 0.5, -6.0]},
	{"lieu": "foret_fleuve", "eclairage": "", "vue": [-4.5, 4.0, 19.6, -2.5, 0.8, 2.0]},
	{"lieu": "portes_veilleuses", "eclairage": "", "vue": [0.0, 2.2, 7.8, 0.0, 3.2, -8.0]},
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
		state.position = Vector3(0, 0, 0)
		# Prologue terminé : aucune scène d'arrivée ne couvre la vue.
		state.flags = {"eclairage": shot.eclairage, "prologue.fini": true}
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
		var path := "res://build/captures/lieu_%s.png" % shot.lieu
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
