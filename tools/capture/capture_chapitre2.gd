extends SceneTree
## Vues des trois lieux du chapitre 2 (Monts Voilés : Crêtes, Forge du sommet, Passe basse), au
## moment où l'histoire les montre, à comparer aux images cibles (docs/design/reference/CH2_*.webp).
## « vue » : caméra libre ; « kame » (sa place, `cap_deg`, `regard_deg`) : caméra du jeu, comme au chapitre 1.
## Affiche le coût estimé au niveau moyen ([SceneStats]).
## Interface masquée. Résultat : build/captures/ch2_<vue>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre2.gd [-- vue…]

const Views := preload("res://tools/capture/capture_chapitre1.gd")
const SHOTS: Array[Dictionary] = [
	{"id": "cretes_arrivee", "lieu": "cretes", "moment": "jour", "vue": [0.0, 4.0, 33.0, 0.0, 2.0, 12.0]},
	{"id": "cretes_sommet", "lieu": "cretes", "moment": "jour", "vue": [0.0, 9.5, -14.0, 0.0, 7.0, -33.0]},
	{"id": "cretes_arrivee_joueur", "lieu": "cretes", "moment": "jour", "kame": [0.0, 28.0], "regard_deg": -6.0},
	{"id": "cretes_milieu_joueur", "lieu": "cretes", "moment": "jour", "kame": [-1.0, 6.0], "regard_deg": -6.0},
	{"id": "cretes_sommet_joueur", "lieu": "cretes", "moment": "jour", "kame": [0.0, -24.0], "regard_deg": -6.0},
	{"id": "cretes_cairn_joueur", "lieu": "cretes", "moment": "jour", "kame": [11.5, -6.2], "cap_deg": -60.0, "regard_deg": -6.0},
	{"id": "cretes_stele", "lieu": "cretes", "moment": "jour", "vue": [0.6, 9.2, -28.8, 0.0, 9.0, -33.0]},
	{"id": "forge_arrivee", "lieu": "forge_sommet", "moment": "jour", "vue": [0.0, 4.0, 33.0, 0.0, 1.0, 10.0]},
	{"id": "forge_fourneau", "lieu": "forge_sommet", "moment": "jour", "vue": [0.0, 5.2, -15.0, 0.0, 2.6, -26.0],
		"drapeaux": {"forge.allumee": false, "deblocage.feu": false}},
	{"id": "forge_allumee", "lieu": "forge_sommet", "moment": "soir", "vue": [0.0, 5.2, -15.0, 0.0, 2.6, -26.0]},
	{"id": "cretes_aiguille", "lieu": "cretes", "moment": "jour", "vue": [-3.5, 6.0, 1.5, -15.0, 3.6, -4.5]},
	{"id": "cretes_cairn", "lieu": "cretes", "moment": "jour", "vue": [9.0, 5.6, -3.5, 15.5, 3.6, -9.3]},
	{"id": "passe_arrivee", "lieu": "passe_basse", "moment": "matin", "vue": [0.0, 11.0, -33.0, 0.0, 6.0, -12.0]},
	{"id": "passe_camp", "lieu": "passe_basse", "moment": "matin", "vue": [3.0, 8.4, -1.5, -7.0, 6.0, -10.0]},
	{"id": "passe_arene", "lieu": "passe_basse", "moment": "matin", "vue": [3.0, 5.0, 13.0, -3.0, 2.0, 26.0]},
	{"id": "passe_haut", "lieu": "passe_basse", "moment": "matin", "vue": [1.0, 12.0, -31.0, -1.0, 6.5, -12.0]},
	{"id": "passe_stele", "lieu": "passe_basse", "moment": "matin", "vue": [1.0, 9.7, -25.4, 3.1, 9.0, -28.6]},
	{"id": "passe_arrivee_joueur", "lieu": "passe_basse", "moment": "matin", "kame": [0.0, -28.0], "cap_deg": 180.0, "regard_deg": -6.0},
	{"id": "passe_belvedere", "lieu": "passe_basse", "moment": "matin", "kame": [-13.2, 15.0], "cap_deg": 0.0, "regard_deg": -4.0},
	{"id": "passe_nuit", "lieu": "passe_basse", "moment": "nuit", "kame": [0.0, -28.0], "cap_deg": 180.0, "regard_deg": -4.0},
	{"id": "passe_camp_joueur", "lieu": "passe_basse", "moment": "matin", "kame": [1.5, -8.0], "cap_deg": 75.0, "regard_deg": -6.0},
	{"id": "passe_descente_joueur", "lieu": "passe_basse", "moment": "matin", "kame": [3.0, 10.0], "cap_deg": 180.0, "regard_deg": -6.0},
	{"id": "passe_arene_joueur", "lieu": "passe_basse", "moment": "matin", "kame": [1.5, 21.0], "cap_deg": 180.0, "regard_deg": -6.0},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for shot in SHOTS:
		if not only.is_empty() and not only.has(shot.id):
			continue
		# Rien n'est dessiné pendant l'attente (rendu logiciel lent) : seules les dernières images comptent.
		RenderingServer.render_loop_enabled = false
		var state := GameState.new()
		state.place = shot.lieu
		state.moment = shot.moment
		# Chapitre fini : aucune scène d'arrivée ne couvre la vue.
		state.flags = {"prologue.fini": true, "chapitre1.fini": true, "ch1.etape": "fin", "ch2.etape": "fin",
			"deblocage.feu": true}
		state.flags.merge(shot.get("drapeaux", {}), true)
		if shot.has("kame"):
			state.position = Vector3(shot.kame[0], 0.0, shot.kame[1])
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		var graphics := root.get_node("Graphics")
		graphics.apply("moyen")
		graphics.apply_to_scene(place)
		print(shot.id, " moyen : ", load("res://game/debug/scene_stats.gd").collect(place))
		graphics.apply("haut")
		graphics.apply_to_scene(place)
		for i in 40:
			await physics_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		if shot.has("vue"):
			Views._free_camera(place, shot.vue)
		else:
			await Views._play_camera(place, shot)
		for i in 20:
			await physics_frame
		# La carte de titre du chapitre arrive après coup : elle ne doit pas rester devant la vue.
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		RenderingServer.render_loop_enabled = true
		for i in 6:
			await process_frame
		var path := "res://build/captures/ch2_%s.png" % shot.id
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
