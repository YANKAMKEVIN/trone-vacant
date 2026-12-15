extends SceneTree
## Planche de contrôle des peaux (docs/tech/peaux.md) : chaque héros de la charte
## (`data/personnages/peau.json` → `controle.heros`), en buste de trois quarts, dans chacune des
## quatre ambiances (fête, drame, aube, jour), posé dans le vrai lieu sous sa vraie lumière.
## Chaque vue est rendue deux fois : en couleurs, puis le masque de peau seul ; les pixels de peau
## sont mesurés ([SkinMetrics]) et comparés aux seuils de la charte.
## Résultat : build/planche_peaux/planche.png, mesures.json ; code de sortie 1 si un héros
## sort de la charte (job « Planche des peaux » de la CI).
## Usage : xvfb-run godot --path . --resolution 640x800 -s tools/capture/planche_peaux.gd [-- --sans-charte]
## --sans-charte : matériau d'origine des GLB, pour l'image « avant ».

const OUT: String = "res://build/planche_peaux"
const CELL: Vector2i = Vector2i(320, 400)

var _sans_charte: bool = false


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_sans_charte = OS.get_cmdline_user_args().has("--sans-charte")
	DirAccess.make_dir_recursive_absolute(OUT)
	var control: Dictionary = SkinLook.data().get("controle", {})
	var heroes: Array = control.get("heros", [])
	var moods: Array = control.get("ambiances", []).duplicate()
	if OS.get_environment("DIAG") == "ecole_dabord":
		moods.reverse()
	var sheet := Image.create(CELL.x * moods.size(), CELL.y * heroes.size(), false, Image.FORMAT_RGB8)
	var masks := Image.create(sheet.get_width(), sheet.get_height(), false, Image.FORMAT_RGB8)
	var report := {}
	var failures: Array[String] = []
	for col in moods.size():
		var mood: Dictionary = moods[col]
		# Repères de durée : la planche a dépassé son temps en CI sans dire où.
		print("ouverture %s (%s)" % [mood.lieu, mood.id])
		var place := await _open_place(mood)
		print("ouvert %s" % mood.lieu)
		for row in heroes.size():
			var id := str(heroes[row])
			var shot := await _shoot(place, id)
			sheet.blit_rect(shot[0], Rect2i(Vector2i.ZERO, CELL), Vector2i(col * CELL.x, row * CELL.y))
			masks.blit_rect(_overlay(shot[0], shot[1]), Rect2i(Vector2i.ZERO, CELL),
				Vector2i(col * CELL.x, row * CELL.y))
			var metrics := SkinMetrics.measure(shot[0], shot[1])
			var issues := SkinMetrics.problems(metrics, control.get("seuils", {}))
			metrics["problemes"] = issues
			report["%s/%s" % [id, mood.id]] = metrics
			for issue in issues:
				failures.append("%s, %s : %s" % [id, mood.nom, issue])
			print("%-8s %-6s %s" % [id, mood.id, _short(metrics)])
		place.queue_free()
		await process_frame
	var suffix := "_avant" if _sans_charte else ""
	sheet.save_png("%s/planche%s.png" % [OUT, suffix])
	masks.save_png("%s/masques%s.png" % [OUT, suffix])
	var file := FileAccess.open("%s/mesures%s.json" % [OUT, suffix], FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  ", false))
	file.close()
	print("Planche : build/planche_peaux/planche%s.png" % suffix)
	for failure in failures:
		print("HORS CHARTE : ", failure)
	quit(1 if not failures.is_empty() and not _sans_charte else 0)


func _open_place(mood: Dictionary) -> Node:
	var state := GameState.new()
	state.place = str(mood.lieu)
	state.moment = str(mood.get("moment", ""))
	state.flags = {"eclairage": str(mood.get("eclairage", "")), "prologue.fini": true}
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	var without := OS.get_environment("DIAG").trim_prefix("sans_")
	if str(mood.lieu) == "ecole_monts" and OS.get_environment("DIAG").begins_with("sans_"):
		for node: Node in place.find_children("*", "", true, false):
			if (without == "lumiere_cuite" and node is LightmapGI) or String(node.name).begins_with(without):
				node.get_parent().remove_child(node)
				node.queue_free()
	for i in 20:
		var from := Time.get_ticks_msec()
		await process_frame
		print("image %d de l'ouverture : %d ms" % [i, Time.get_ticks_msec() - from])
	for layer in place.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	place.player.visible = false
	# Une scène d'arrivée peut partir pendant la planche : sa caméra de dialogue ne doit pas
	# prendre la place de celle de la planche.
	if place.story.staging != null:
		place.story.staging.free()
	return place


## [couleurs, masque] du héros [param id] posé au point d'arrivée du lieu.
func _shoot(place: Node, id: String) -> Array[Image]:
	var body := CharacterModel.create(id)
	place.add_child(body)
	if _sans_charte:
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			for s in mesh.get_surface_override_material_count():
				mesh.set_surface_override_material(s, null)
	var spot: Vector3 = place.player.global_position
	body.global_position = spot
	# Le modèle regarde vers −z (yaw_offset_deg) : la caméra se place devant lui, côté intérieur
	# du lieu (le point d'arrivée est près de l'entrée, en +z) ; trois quarts [D].
	body.rotation.y = deg_to_rad(25.0)
	var height := body.height()
	var camera := Camera3D.new()
	camera.fov = 35.0
	place.add_child(camera)
	var target := spot + Vector3(0, height * 0.82, 0)
	camera.global_position = target + Vector3(0, height * 0.05, -(height * 0.95 + 0.35))
	camera.look_at(target)
	camera.make_current()
	for i in 10:
		await process_frame
	var beauty := _grab()
	# Masque : seul le calque des personnages, la peau en blanc.
	var saved_mask := body.skinned
	_set_mask_view(body, 1.0)
	camera.cull_mask = 1 << (CharacterModel.CHARACTER_LAYER - 1)
	camera.environment = _black_environment()
	for i in 3:
		await process_frame
	var mask := _grab()
	if not saved_mask or _sans_charte:
		mask = await _mask_from_skin(body, mask)
	# Matériaux partagés entre les corps d'un même personnage : le suivant rend ses couleurs.
	_set_mask_view(body, 0.0)
	camera.queue_free()
	body.queue_free()
	await process_frame
	return [beauty, mask]


func _black_environment() -> Environment:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color.BLACK
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.BLACK
	return environment


func _grab() -> Image:
	var image := root.get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	var size := image.get_size()
	var cut := Rect2i((size.x - CELL.x * size.y / CELL.y) / 2, 0, CELL.x * size.y / CELL.y, size.y)
	var cell := image.get_region(cut)
	cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
	return cell


func _set_mask_view(body: Node, value: float) -> void:
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		for s in mesh.get_surface_override_material_count():
			var material := mesh.get_surface_override_material(s)
			if material is ShaderMaterial:
				(material as ShaderMaterial).set_shader_parameter("vue_masque", value)


## Image « avant » : le matériau d'origine ne sait pas rendre son masque ; on le rend avec la
## charte le temps d'une image.
func _mask_from_skin(body: Node, fallback: Image) -> Image:
	if SkinLook.apply(body, str(body.id)) == 0:
		return fallback
	_set_mask_view(body, 1.0)
	for i in 3:
		await process_frame
	return _grab()


## Relecture du masque : l'image assombrie, la peau mesurée en pleine couleur.
func _overlay(beauty: Image, mask: Image) -> Image:
	var out := beauty.duplicate()
	for y in out.get_height():
		for x in out.get_width():
			if mask.get_pixel(x, y).r <= 0.6:
				out.set_pixel(x, y, out.get_pixel(x, y).darkened(0.8))
	return out


func _short(metrics: Dictionary) -> String:
	if int(metrics.get("pixels", 0)) == 0:
		return "aucun pixel de peau"
	return "L %.1f  C %.1f  h %.0f  modelé %.1f  (%d px) %s" % [metrics.clarte, metrics.chroma,
		metrics.teinte, metrics.modele, metrics.pixels, metrics.get("problemes", [])]
