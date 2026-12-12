extends SceneTree
## Écrit en JSON la place de chaque utilisateur d'une lumière cuite dans sa carte (tranche,
## rectangle en fraction de la tranche) et les texels bruts de sa carte .exr (demi-flottants RGB),
## pour tools/lumiere/alleger.py.
## Usage : godot --headless --path . -s tools/lumiere/cartes_utilisees.gd -- <x.lmbake> <x.exr>
##         <sortie.json> <sortie.raw>


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var data := load(args[0]) as LightmapGIData
	if data == null:
		push_error("Lumière cuite illisible : %s" % args[0])
		quit(1)
		return
	var users: Array = data.get("user_data")
	var out: Array = []
	# user_data : chemin, rectangle UV, tranche, sous-instance, à la suite.
	for i in range(0, users.size(), 4):
		var rect: Rect2 = users[i + 1]
		out.append({"chemin": str(users[i]), "tranche": int(users[i + 2]),
			"rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y]})
	var image := Image.load_from_file(args[1])
	if image == null or image.is_empty():
		push_error("Carte illisible : %s" % args[1])
		quit(1)
		return
	image.convert(Image.FORMAT_RGBH)
	var raw := FileAccess.open(args[3], FileAccess.WRITE)
	raw.store_buffer(image.get_data())
	var file := FileAccess.open(args[2], FileAccess.WRITE)
	file.store_string(JSON.stringify({"largeur": image.get_width(), "hauteur": image.get_height(),
		"utilisateurs": out}))
	quit(0)
