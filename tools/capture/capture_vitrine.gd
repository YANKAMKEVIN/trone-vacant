extends SceneTree
## Vues fixes d'un lieu vitrine, reprises à chaque étape du lot pour comparer avant et après.
## Usage : godot --path . -s tools/capture/capture_vitrine.gd -- <lieu> <étiquette> [moment] [vue…]
## Résultat : build/captures/vitrine_<lieu>_<vue>_<étiquette>.png. Interface masquée.

## Par lieu et par vue : œil puis cible, [x, hauteur au-dessus du sol, z].
const VIEWS: Dictionary = {
	"savanes_region": {
		"depart": [[0.0, 3.4, 146.0], [0.0, 1.0, 60.0]],
		"village": [[4.0, 9.0, 66.0], [0.0, 2.0, 0.0]],
		"marche": [[8.0, 2.2, 14.0], [28.0, 1.5, 24.0]],
		"est": [[44.0, 5.0, 8.0], [92.0, 0.0, 0.0]],
		"ouest": [[-60.0, 4.0, 14.0], [-104.0, 6.0, -4.0]],
		"sommet": [[-134.0, 4.0, -18.0], [0.0, 6.0, -90.0]],
		"grenier": [[4.0, 3.0, -62.0], [0.0, 12.0, -120.0]],
		"parvis": [[-7.0, 11.5, -84.0], [0.0, 20.0, -122.0]],
		"porte": [[3.0, 3.6, 54.0], [0.0, 7.0, 41.0]],
		"etals": [[22.0, 3.7, 22.5], [16.5, 3.0, 17.0]],
		"puits": [[-5.0, 3.8, 10.5], [-9.5, 3.4, 5.0]],
		"pileuses": [[-16.0, 1.9, 24.4], [-19.0, 1.0, 20.4]],
		"anciens": [[1.5, 1.8, 8.4], [5.4, 1.1, 4.0]],
		"comptoir": [[20.4, 1.8, 20.6], [18.4, 1.3, 16.6]],
		"troupeau": [[-12.0, 1.9, -15.0], [-20.0, 0.9, -21.5]],
		"place": [[-7.5, 2.6, 17.0], [3.0, 3.4, -4.0]],
		"nord": [[-1.0, 2.4, -33.0], [2.0, 2.6, -8.0]],
		"haut": [[-30.0, 22.0, 46.0], [2.0, 0.0, 0.0]],
		"foyer": [[2.6, 1.9, 6.6], [7.4, 0.9, 3.2]],
		"camp": [[108.0, 3.0, -42.0], [99.0, 1.0, -53.0]],
		"lucarne": [[-24.0, 4.0, -101.0], [-13.0, 3.0, -108.0]],
		"pont": [[60.5, 2.8, 4.5], [76.0, 0.8, 0.0]],
	},
	"foret_region": {
		"depart": [[0.0, 3.0, 146.0], [16.0, 2.0, 112.0]],
		"village": [[6.0, 3.2, 38.0], [0.0, 5.0, -4.0]],
		"fromager": [[88.0, 3.0, 50.0], [112.0, 14.0, 80.0]],
		"ravin": [[-84.0, 3.0, 2.0], [-128.0, 2.0, -26.0]],
		"sommet": [[2.0, 12.0, -108.0], [0.0, 0.0, 0.0]],
		"place": [[13.0, 2.0, 22.0], [22.0, 1.4, 12.0]],
		"travail": [[-15.0, 2.0, 9.5], [-19.0, 0.9, 13.0]],
		"camp": [[104.0, 2.6, -18.0], [120.0, 1.4, -31.0]],
		"bois": [[-42.0, 3.0, -106.0], [-58.0, 2.6, -112.0]],
		"gue": [[-24.0, 3.6, 35.0], [-44.0, 0.0, 52.0]],
		"haut": [[-60.0, 70.0, 120.0], [0.0, 0.0, 0.0]],
	},
	"collines_region": {
		"depart": [[0.0, 3.0, 146.0], [10.0, 0.0, 112.0]],
		"village": [[2.0, 3.4, 40.0], [0.0, 3.0, 0.0]],
		"place": [[9.0, 2.2, 17.0], [-3.0, 2.0, 1.0]],
		"forge": [[6.5, 2.0, 9.0], [16.0, 1.2, 17.0]],
		"fosse": [[62.0, 8.0, 2.0], [104.0, 2.0, 12.0]],
		"fond": [[111.0, 2.4, 18.0], [103.0, 2.6, -2.0]],
		"crete": [[-108.0, 5.0, 4.0], [-121.0, 6.0, -40.0]],
		"montee": [[-46.0, 3.0, 9.0], [-84.0, 14.0, -24.0]],
		"cour": [[0.0, 3.0, -66.0], [0.0, 9.0, -104.0]],
		"coulee": [[29.0, 4.0, -44.0], [21.0, 1.0, -74.0]],
		"haut": [[-20.0, 60.0, 100.0], [10.0, 0.0, -10.0]],
	},
	"fleuve_region": {
		"depart": [[0.0, 3.0, 146.0], [10.0, 0.0, 112.0]],
		"village": [[2.0, 2.6, 46.0], [0.0, 3.4, 4.0]],
		"coeur": [[8.6, 2.2, 16.0], [-4.0, 3.0, 2.0]],
		"eau": [[14.0, 1.4, 32.0], [-16.0, 2.6, 8.0]],
		"mangrove": [[-60.0, 2.2, 13.0], [-86.0, 2.0, 0.0]],
		"royale": [[-60.0, 2.4, 30.0], [-71.0, 1.0, 40.0]],
		"gue": [[-34.0, 3.0, -90.0], [-6.0, 0.4, -98.0]],
		"salines": [[64.0, 3.4, 30.0], [84.0, 0.6, 46.0]],
		"peage": [[84.0, 2.6, 4.0], [100.0, 5.0, -44.0]],
		"chaine": [[100.0, 2.6, -56.0], [116.0, 3.0, -74.0]],
		"haut": [[-20.0, 56.0, 96.0], [10.0, 0.0, -10.0]],
	},
	"terres_region": {
		"depart": [[0.0, 3.0, 146.0], [14.0, 0.0, 118.0]],
		"porte": [[2.0, 2.6, 56.0], [0.0, 3.6, 30.0]],
		"village": [[1.0, 2.6, 26.0], [2.0, 3.0, -6.0]],
		"tour": [[-3.0, 2.0, 4.0], [10.0, 5.0, -9.0]],
		"vallee": [[84.0, 3.0, 8.0], [108.0, 1.0, 54.0]],
		"bergeries": [[106.0, 2.6, -18.0], [94.0, 1.0, -40.0]],
		"pierre": [[4.0, 2.6, -66.0], [0.0, 3.6, -88.0]],
		"pont": [[-36.0, 2.6, 8.0], [-62.0, 0.6, 3.0]],
		"cretes": [[-92.0, 3.0, 2.0], [-106.0, 4.0, 20.0]],
		"fort": [[-110.0, 3.0, -40.0], [-88.0, 3.0, -62.0]],
		"feu": [[-62.0, 2.4, -88.0], [-71.0, 6.0, -106.0]],
		"haut": [[-20.0, 60.0, 110.0], [0.0, 0.0, 0.0]],
	},
	"lacs_region": {
		"depart": [[0.0, 3.0, 146.0], [16.0, 0.0, 110.0]],
		"porte": [[2.0, 2.4, 56.0], [0.0, 3.4, 36.0]],
		"village": [[4.0, 2.6, 31.0], [-4.0, 2.4, 0.0]],
		"puits": [[8.0, 2.0, 16.0], [-3.0, 2.2, 5.0]],
		"rizieres": [[66.0, 3.0, 16.0], [92.0, 4.0, -4.0]],
		"terrasse": [[106.0, 3.0, -36.0], [60.0, -8.0, -20.0]],
		"ilot": [[94.0, 2.6, -92.0], [70.0, 1.6, -100.0]],
		"eteints": [[24.0, 2.4, -96.0], [-6.0, 1.0, -99.0]],
		"camp": [[-64.0, 2.6, -14.0], [-84.0, 3.0, -42.0]],
		"colonne": [[-92.0, 3.0, -58.0], [-99.0, 12.0, -90.0]],
		"sommet": [[-84.0, 2.4, -100.0], [-100.0, 5.0, -93.0]],
		"haut": [[-20.0, 56.0, 100.0], [0.0, 0.0, 0.0]],
	},
	"capitale_region": {
		"depart": [[0.0, 4.0, 134.0], [0.0, 14.0, 40.0]],
		"porte": [[4.0, 3.0, 74.0], [0.0, 9.0, 30.0]],
		"marche": [[2.0, 3.4, 26.0], [0.0, 12.0, -40.0]],
		"escalier": [[-6.0, 3.0, -12.0], [4.0, 16.0, -60.0]],
		"cour": [[0.0, 3.0, -62.0], [0.0, 9.0, -100.0]],
		"rue": [[-22.0, 3.0, 6.0], [-60.0, 3.0, -10.0]],
		"toits": [[-52.0, 3.0, -54.0], [-10.0, 8.0, -90.0]],
		"jardins": [[56.0, 3.0, -92.0], [56.0, 2.0, -120.0]],
		"port": [[84.0, 3.0, -12.0], [110.0, 4.0, -34.0]],
		"faubourg": [[-94.0, 3.0, 84.0], [-120.0, 1.0, 76.0]],
		"breche": [[-36.0, 3.0, 74.0], [-42.0, 6.0, 30.0]],
		"haut": [[70.0, 70.0, 120.0], [-10.0, 0.0, -20.0]],
	},
	"gue_region": {
		"depart": [[121.0, 3.0, 143.0], [104.0, 0.0, 112.0]],
		"marais": [[78.0, 2.6, 74.0], [46.0, 6.0, 26.0]],
		"gue": [[40.0, 2.8, 12.0], [-14.0, 6.0, 0.0]],
		"milieu": [[2.0, 2.4, 13.0], [-26.0, 6.0, 0.0]],
		"ouest": [[-92.0, 3.0, -98.0], [-50.0, -8.0, -34.0]],
		"rive": [[-52.0, 3.0, -30.0], [0.0, 5.0, 4.0]],
		"camp": [[92.0, 3.0, -63.0], [92.0, 2.0, -100.0]],
		"camp2": [[105.0, 3.0, -100.0], [78.0, 1.6, -78.0]],
		"bac": [[38.0, 3.0, -97.0], [-20.0, -1.0, -100.0]],
		"haut": [[10.0, 90.0, 130.0], [10.0, 0.0, 0.0]],
	},
	"source_region": {
		"cour": [[-31.0, 4.0, -11.0], [-48.0, 2.6, -38.0]],
		"cour2": [[-58.0, 2.6, -30.0], [-20.0, 3.0, -32.0]],
		"bassin": [[-44.0, 2.6, -74.0], [-45.0, 4.0, -96.0]],
		"terrasses": [[-82.0, 3.0, -31.0], [-108.0, 0.0, -20.0]],
		"gorge": [[-86.0, 3.0, 84.0], [-106.0, 4.0, 100.0]],
		"echos": [[-68.0, 3.0, 2.0], [-82.0, 1.0, 26.0]],
		"chemin": [[-24.0, 3.0, 3.0], [18.0, -4.0, 16.0]],
		"vallee": [[37.0, 3.0, 28.0], [74.0, -6.0, 66.0]],
		"kossa": [[96.0, 3.0, 92.0], [98.0, 4.0, 66.0]],
		"kossa2": [[90.0, 3.0, 52.0], [112.0, 2.0, 78.0]],
		"marais": [[97.0, 3.0, 33.0], [100.0, 0.6, 4.0]],
		"digue": [[90.0, 3.0, -40.0], [100.0, 2.0, -66.0]],
		"haut": [[10.0, 90.0, 140.0], [10.0, 0.0, 0.0]],
	},
	"monts_region": {
		"depart": [[0.0, 3.0, 147.0], [12.0, 1.0, 118.0]],
		"sentier": [[-6.0, 2.6, 76.0], [0.0, 7.0, 36.0]],
		"ecole": [[1.0, 3.0, 35.0], [0.0, 3.0, 0.0]],
		"cour": [[33.0, 2.6, 20.0], [47.0, 0.6, 6.0]],
		"falaise": [[24.0, 2.6, -12.0], [44.0, 1.0, -28.0]],
		"cercle": [[0.0, 3.0, -48.0], [0.0, 1.0, -68.0]],
		"pont": [[76.0, 2.6, -31.0], [80.0, 2.0, -62.0]],
		"sommet": [[80.0, 2.6, -99.0], [90.0, 4.0, -114.0]],
		"forge": [[-69.0, 2.6, -71.0], [-82.0, 3.0, -84.0]],
		"foret": [[-52.0, 2.4, 26.0], [-84.0, 1.0, 42.0]],
		"passe": [[78.0, 2.6, 48.0], [87.0, 1.0, 74.0]],
		"haut": [[-10.0, 90.0, 120.0], [0.0, 0.0, -10.0]],
	},
	"kelenga": {
		"arrivee": [[1.4, 2.7, 22.6], [-0.8, 2.2, 0.0]],
		"place": [[9.5, 2.0, 9.0], [-3.0, 2.2, -6.0]],
		"ruelle": [[-7.0, 1.9, 13.5], [-14.0, 1.6, -4.0]],
		"cour": [[-6.8, 1.9, -5.2], [-13.4, 1.1, -9.6]],
		"cour_est": [[5.2, 1.9, -4.2], [11.8, 1.2, -9.2]],
		"enclos": [[-10.6, 2.0, -11.2], [-16.0, 0.6, -15.3]],
		"belvedere": [[24.0, 11.0, 25.0], [-5.0, 0.0, -8.0]],
	},
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var args := OS.get_cmdline_user_args()
	var place_id := args[0]
	var label := args[1]
	var state := GameState.new()
	state.place = place_id
	state.moment = args[2] if args.size() > 2 else "soir"
	state.flags = {"prologue.fini": true}
	if not OS.get_environment("ETAPE").is_empty():  # étape du chapitre 5 : ETAPE=kelenga (Tribut), ETAPE=serment
		state.flags.merge({"ch5.etape": OS.get_environment("ETAPE"), "ch5.pas": 5, "recit.ch5_03_feu": true})
		if OS.get_environment("ETAPE") == "serment":
			state.flags.merge({"recit.ch5_11_massamba": true, "region.savanes.rallume": true})
	for flag in OS.get_environment("DRAPEAUX").split(",", false):  # DRAPEAUX=ch8.source=liberee,region.foret.rallume
		var pair := flag.split("=")
		state.flags[pair[0]] = pair[1] if pair.size() > 1 else true
	var graphics: Node = root.get_node("Graphics")
	graphics.apply("haut")
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	graphics.apply_to_scene(place)
	for i in 20:
		await process_frame
	for layer in place.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	# Un combat qui s'ouvre sur le héros cacherait la vue.
	for node: Node in place.get_children():
		if node.get_script() != null and node.get_script().resource_path.ends_with("encounter_field.gd"):
			node.set_physics_process(false)
	var camera := Camera3D.new()
	camera.fov = 50.0
	place.add_child(camera)
	var views: Dictionary = VIEWS[place_id]
	for view: String in views:
		if args.size() > 3 and not view in args.slice(3):
			continue
		var eye: Array = views[view][0]
		var aim: Array = views[view][1]
		camera.global_position = Vector3(eye[0], eye[1] + place.layout.ground_y(eye[0], eye[2]), eye[2])
		camera.look_at(Vector3(aim[0], aim[1] + place.layout.ground_y(aim[0], aim[2]), aim[2]))
		camera.make_current()
		# La vie du lieu suit le héros : il est là où l'on regarde, hors du cadre.
		if place.layout.region != null and view != "depart":
			place.player.global_position = Vector3(eye[0], place.layout.ground_y(eye[0], eye[2]), eye[2])
			place.player.visible = false
			if place.followers != null:
				place.followers.visible = false
			if place.life != null:
				place.life.choose(Vector2(eye[0], eye[2]))
			for i in 40:
				await process_frame
		var grass := place.get_node_or_null("Herbes")
		if grass != null:
			grass.hero = camera
			grass._process(0.0)
			grass.refresh(Vector2(eye[0], eye[2]), 999)
		for i in 6:
			await process_frame
		var path := "res://build/captures/vitrine_%s_%s_%s.png" % [place_id, view, label]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
	quit()
