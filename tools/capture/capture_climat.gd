extends SceneTree
## Captures du climat sur le banc d'essai (lot 2) : pour chaque région, une planche de ses
## quatre moments (matin, jour, soir, nuit), enregistrée dans build/captures/climat/<région>.png.
## Usage : godot --path . -s tools/capture/capture_climat.gd -- [--regions=a,b] [--graphismes=haut]
##         [--moments=matin,soir] [--vue=x,y,z,cx,cy,cz]
## Avec --vue, une caméra libre remplace celle qui suit Kamé (pour voir le ciel en entier).

const OUT: String = "res://build/captures/climat"
## Images attendues avant la photo : les particules et le brouillard se posent.
const SETTLE_FRAMES: int = 45


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	var regions: Array[String] = []
	var moments: Array[String] = []
	var view := PackedFloat64Array()
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		if arg.begins_with("--graphismes="):
			tier = value
		elif arg.begins_with("--regions="):
			regions.assign(value.split(",", false))
		elif arg.begins_with("--moments="):
			moments.assign(value.split(",", false))
		elif arg.begins_with("--vue="):
			view = value.split_floats(",")
	var catalog := ClimateCatalog.shared()
	if regions.is_empty():
		regions.assign(catalog.regions.keys())
	if moments.is_empty():
		moments = catalog.moments
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	DirAccess.make_dir_recursive_absolute(OUT)
	for region in regions:
		var shots: Array[Image] = []
		for moment in moments:
			shots.append(await _shot(region, moment, view, graphics))
		var sheet := _sheet(shots)
		var path := "%s/%s_%s.png" % [OUT, region, tier]
		sheet.save_png(path)
		print("Capture : ", path)
	quit()


func _shot(region: String, moment: String, view: PackedFloat64Array, graphics: Node) -> Image:
	var data := DataFile.load_dict("res://data/debug_start/banc_climat.json")
	# Chargé à l'exécution : le lieu parle aux autoloads, inconnus quand ce script se compile.
	var place: Node = load("res://game/world/place.gd").create(GameState.from_dict(data))
	place.climate_override = {"region": region, "moment": moment}
	root.add_child(place)
	graphics.apply_to_scene(place)
	if view.size() == 6:
		var free := Camera3D.new()
		free.fov = 55.0
		place.add_child(free)
		free.global_position = Vector3(view[0], view[1], view[2])
		free.look_at(Vector3(view[3], view[4], view[5]))
		free.make_current()
	for i in SETTLE_FRAMES:
		await process_frame
	var image := root.get_viewport().get_texture().get_image()
	place.queue_free()
	await process_frame
	return image


## Planche 2 × 2 (ou en ligne s'il y a moins de quatre images), à la taille d'un écran.
func _sheet(shots: Array[Image]) -> Image:
	var size := shots[0].get_size()
	var columns := 2 if shots.size() > 1 else 1
	var rows := ceili(shots.size() / float(columns))
	var cell := Vector2i(size.x / columns, size.y / columns)
	var sheet := Image.create(cell.x * columns, cell.y * rows, false, Image.FORMAT_RGB8)
	for i in shots.size():
		var shot := shots[i]
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(cell.x, cell.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(i % columns * cell.x, i / columns * cell.y))
	return sheet
