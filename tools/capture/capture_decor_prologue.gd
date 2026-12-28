extends SceneTree
## Décor du prologue (jardins, forêt du fleuve, appartements, portes, grande cour), pour relecture : le cadrage des
## images cibles, la caméra de jeu telle que le joueur la reçoit, et le même endroit les yeux levés.
## Affiche aussi le coût estimé ([SceneStats]). Interface masquée ; prologue terminé, donc sans
## personnages de scène. Résultat : build/captures/decor_<nom>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_decor_prologue.gd [-- nom… niveau=bas]

const SHOTS: Array[Dictionary] = [
	{"nom": "jardins_cible", "lieu": "jardins_fleuve", "kame": [0.0, 10.0], "vue": [0.0, 6.0, 11.8, 0.0, 0.5, -6.0]},
	{"nom": "jardins_joueur", "lieu": "jardins_fleuve", "kame": [0.0, 1.0]},
	{"nom": "jardins_regard", "lieu": "jardins_fleuve", "kame": [0.0, 1.0], "regard_deg": -8.0},
	{"nom": "jardins_arche", "lieu": "jardins_fleuve", "kame": [0.0, -7.5], "regard_deg": -8.0},
	{"nom": "foret_cible", "lieu": "foret_fleuve", "kame": [-4.5, 17.0], "vue": [-4.5, 4.0, 19.6, -2.5, 0.8, 2.0]},
	{"nom": "foret_joueur", "lieu": "foret_fleuve", "kame": [-3.4, 4.6]},
	{"nom": "foret_regard", "lieu": "foret_fleuve", "kame": [-3.4, 4.6], "regard_deg": -8.0},
	{"nom": "foret_fleuve", "lieu": "foret_fleuve", "kame": [-3.6, -13.5], "regard_deg": -8.0},
	{"nom": "foret_retour", "lieu": "foret_fleuve", "kame": [-4.0, -10.0], "regard_deg": -10.0, "cap_deg": 160.0},
	{"nom": "appart_nuit_cible", "lieu": "appartements_aube", "kame": [0.0, 1.5], "vue": [0.0, 2.6, 6.6, 0.0, 0.9, -4.0]},
	{"nom": "appart_nuit_joueur", "lieu": "appartements_aube", "kame": [0.0, 2.2]},
	{"nom": "appart_nuit_fenetre", "lieu": "appartements_aube", "kame": [0.0, 1.5], "vue": [-4.2, 1.9, 3.6, 3.2, 1.0, -0.6]},
	{"nom": "appart_chevets", "lieu": "appartements_aube", "kame": [0.0, 5.0], "vue": [0.0, 2.7, -1.6, 0.0, 1.0, -5.8]},
	{"nom": "appart_nuit_nale", "lieu": "appartements_aube", "kame": [0.4, -1.6], "vue": [1.6, 1.7, 0.6, 0.0, 0.9, -5.0]},
	{"nom": "appart_fete_cible", "lieu": "appartements_aube", "eclairage": "fete", "kame": [0.0, 1.5], "vue": [0.0, 2.6, 6.6, 0.0, 0.9, -4.0]},
	{"nom": "appart_fete_joueur", "lieu": "appartements_aube", "eclairage": "fete", "kame": [0.0, 2.2]},
	{"nom": "portes_cible", "lieu": "portes_veilleuses", "eclairage": "", "kame": [0.0, 2.0], "vue": [0.0, 1.9, 7.8, 0.0, 4.4, -8.0]},
	{"nom": "portes_joueur", "lieu": "portes_veilleuses", "eclairage": "", "kame": [0.0, 1.0]},
	{"nom": "portes_arrivee", "lieu": "portes_veilleuses", "eclairage": "aube", "kame": [0.0, 6.0], "images": 220, "drapeaux": {"prologue.en_cours": true, "heros": "sika"}},
	{"nom": "portes_ouest", "lieu": "portes_veilleuses", "eclairage": "", "kame": [0.0, 6.0], "vue": [3.0, 3.0, 5.0, -8.0, 6.5, -3.0]},
	{"nom": "portes_regard", "lieu": "portes_veilleuses", "eclairage": "", "kame": [0.0, 0.0], "regard_deg": 12.0},
	{"nom": "portes_chute", "lieu": "portes_veilleuses", "eclairage": "", "kame": [0.0, 5.0], "vue": [3.6, 3.0, -0.5, 0.0, 6.2, -8.0]},
	{"nom": "cour_fete_cible", "lieu": "grande_cour", "eclairage": "fete", "kame": [0.0, 6.0], "vue": [0.0, 6.6, 11.6, 0.0, 2.6, -8.0]},
	{"nom": "cour_fete_joueur", "lieu": "grande_cour", "eclairage": "fete", "kame": [0.0, 6.0]},
	{"nom": "cour_fete_regard", "lieu": "grande_cour", "eclairage": "fete", "kame": [2.0, 4.0], "regard_deg": -4.0, "cap_deg": 45.0},
	{"nom": "cour_griot", "lieu": "grande_cour", "eclairage": "fete", "kame": [-1.0, 7.0], "vue": [0.9, 1.9, 3.6, 0.0, 1.5, 0.0]},
	{"nom": "cour_couronnement_cible", "lieu": "grande_cour", "eclairage": "couronnement", "kame": [0.0, 6.0], "vue": [0.0, 6.6, 11.6, 0.0, 2.6, -8.0]},
	{"nom": "cour_nuit_cible", "lieu": "grande_cour", "kame": [0.0, 6.0], "vue": [0.0, 6.6, 11.6, 0.0, 2.6, -8.0]},
	{"nom": "cour_siege_cible", "lieu": "grande_cour", "eclairage": "siege", "kame": [0.0, 6.0], "vue": [0.0, 6.6, 11.6, 0.0, 2.6, -8.0]},
	{"nom": "cour_aube_cible", "lieu": "grande_cour", "eclairage": "aube", "kame": [0.0, 6.0], "vue": [0.0, 6.6, 11.6, 0.0, 2.6, -8.0]},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only: Array = Array(OS.get_cmdline_user_args())
	var tier := "haut"
	for word: String in only.duplicate():
		if word.begins_with("niveau="):
			tier = word.trim_prefix("niveau=")
			only.erase(word)
	for shot in SHOTS:
		if not only.is_empty() and not only.has(shot.nom):
			continue
		RenderingServer.render_loop_enabled = false
		var state := GameState.new()
		state.place = shot.lieu
		state.position = Vector3(shot.kame[0], 0.0, shot.kame[1])
		state.flags = {"eclairage": shot.get("eclairage", "nuit"), "prologue.fini": true}
		if shot.has("drapeaux"):
			state.flags.erase("prologue.fini")
			state.flags.merge(shot.drapeaux)
		var graphics := root.get_node("Graphics")
		graphics.apply(tier)
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		graphics.apply_to_scene(place)
		print(shot.nom, " ", tier, " : ", load("res://game/debug/scene_stats.gd").collect(place))
		for i in int(shot.get("images", 40)):  # 220 : l'ouverture du lieu est passée, le joueur a la main
			await physics_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		if shot.has("vue"):
			var view: Array = shot.vue
			var camera := Camera3D.new()
			camera.fov = 60.0
			place.add_child(camera)
			camera.global_position = Vector3(view[0], view[1], view[2])
			camera.look_at(Vector3(view[3], view[4], view[5]))
			camera.make_current()
		else:
			var rig: Node3D = place.camera_rig
			rig.rotate_by(deg_to_rad(float(shot.get("cap_deg", 0.0))))
			if shot.has("regard_deg"):
				rig.tilt_by(deg_to_rad(float(shot.regard_deg)) - rig.pitch)
			for i in 20:
				await physics_frame
		print(shot.nom, " ", tier, " avec personnages : ", load("res://game/debug/scene_stats.gd").collect(place))
		RenderingServer.render_loop_enabled = true
		for i in 5:
			await process_frame
		var path := "res://build/captures/decor_%s.png" % shot.nom
		root.get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
