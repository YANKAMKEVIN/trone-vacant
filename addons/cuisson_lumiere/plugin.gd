@tool
extends EditorPlugin
## Cuisson de la lumière indirecte d'un lieu, lancée par tools/cuire_lumiere.sh (éditeur sous
## Xvfb, Vulkan logiciel ou carte graphique). Sans l'option
## `--cuire-lumiere=<lieu>[:<éclairage>[:<moment>]]` l'extension ne fait rien. Le lieu est bâti comme en jeu ([RoomBuilder], [RoomLighting],
## [BakedLight]), la lumière est cuite par le moteur, puis les objets peints sont retirés des
## utilisateurs de la carte (ils ne servaient qu'à faire de l'ombre et renvoyer la lumière).

const SCENE_DIR: String = "res://build/cuisson/"
const OPTION: String = "--cuire-lumiere="

## Heure du dernier import de l'éditeur (ms), pour attendre le calme avant la cuisson.
var _last_import: int = 0


func _enter_tree() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(OPTION):
			_bake.call_deferred(arg.trim_prefix(OPTION))


## Cuit chaque cible de la liste (séparées par des virgules) dans la même séance de l'éditeur :
## les quatre moments d'un lieu en plein air sans relancer l'éditeur à chaque fois.
func _bake(targets: String) -> void:
	var failed := 0
	for target in targets.split(",", false):
		var message: String = await _bake_one(target)
		if message.begins_with("!"):
			failed += 1
			printerr(message.trim_prefix("!"))
		else:
			print(message)
		if EditorInterface.get_edited_scene_root() != null:
			EditorInterface.close_scene()
	get_tree().quit(1 if failed > 0 else 0)


## Cuit une cible `<lieu>[:<éclairage>[:<moment>]]` ; rend le message (« ! » devant : échec).
func _bake_one(target: String) -> String:
	var place_id := target.get_slice(":", 0)
	var lighting := target.get_slice(":", 1) if target.contains(":") else ""
	var moment := target.get_slice(":", 2) if target.count(":") >= 2 else ""
	var layout := RoomLayout.load_place(place_id, lighting)
	var output := BakedLight.file_of(layout, moment)
	if layout.id.is_empty() or output.is_empty():
		return "!Lieu inconnu ou sans « lumiere_cuite.fichier » : %s" % target
	# L'éditeur finit d'abord son premier parcours des fichiers (un nouveau parcours pendant
	# celui-ci le fait tomber).
	await _settle()
	# Une scène vide « Lieu » ouverte dans l'éditeur : la cuisson part de la scène éditée.
	DirAccess.make_dir_recursive_absolute(SCENE_DIR)
	DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	var scene_path := SCENE_DIR + output.get_file().get_basename() + "_" + place_id + ".tscn"
	var shell := Node3D.new()
	shell.name = "Lieu"
	var packed := PackedScene.new()
	packed.pack(shell)
	ResourceSaver.save(packed, scene_path)
	shell.free()
	# Le dossier de sortie doit être connu de l'éditeur avant que la cuisson y importe sa carte.
	EditorInterface.get_resource_filesystem().scan()
	await _settle()
	EditorInterface.open_scene_from_path(scene_path)
	await get_tree().create_timer(1.0).timeout
	var place := EditorInterface.get_edited_scene_root() as Node3D
	if moment.is_empty():
		moment = str(layout.data.get("climat", {}).get("moment", "jour"))
	var sky := _sky(layout, moment)
	RoomBuilder.build(layout, place)
	RoomLighting.build(layout, place, not sky.is_empty())
	BakedLight.prepare(place, true)
	if sky.is_empty():
		_add_fill(place, layout, layout.data.get("lumiere_cuite", {}).get("remplissage", {}))
	else:
		_add_sun(place, sky)
	var props := _unwrap_props(place)
	# La cuisson ne cherche que les nœuds de la scène éditée (ceux qu'elle possède).
	for node in place.find_children("*", "", true, false):
		node.owner = place
	var gi := LightmapGI.new()
	gi.name = BakedLight.NODE_NAME
	_configure(gi, layout.data.get("lumiere_cuite", {}))
	if not sky.is_empty():
		# Plein air : le ciel du moment éclaire tout (ombre douce sous les auvents, entre les cases).
		gi.interior = false
		gi.environment_mode = LightmapGI.ENVIRONMENT_MODE_CUSTOM_COLOR
		# La couleur du ciel de la cuisson est lue telle quelle (linéaire) ; celle de l'ambiance
		# en jeu est en sRGB : on la convertit (sinon la nuit sort trois fois trop claire).
		gi.environment_custom_color = (sky.ambiance as Color).srgb_to_linear()
		gi.environment_custom_energy = 1.0
	place.add_child(gi)
	gi.owner = place
	# Les textures des objets peuvent être réimportées à leur premier usage en 3D : la cuisson
	# réimporte sa carte à la fin, ce qui échoue pendant un autre import.
	await _settle()
	EditorInterface.edit_node(gi)
	await get_tree().create_timer(1.0).timeout
	var button := _bake_button()
	if button == null:
		return "!Bouton de cuisson introuvable dans l'éditeur"
	var started := Time.get_ticks_msec()
	# Un import lancé par l'éditeur pendant la cuisson fait échouer l'écriture de la carte :
	# on recommence (trois essais).
	for attempt in 3:
		await _settle()
		button.pressed.emit()
		await get_tree().process_frame
		for dialog in get_tree().root.find_children("*", "EditorFileDialog", true, false):
			var files := dialog as EditorFileDialog
			if files.visible:
				files.hide()
				files.file_selected.emit(output)
		await get_tree().process_frame
		if gi.light_data != null:
			break
		for node in get_tree().root.find_children("*", "AcceptDialog", true, false):
			var message := node as AcceptDialog
			if message.visible:
				printerr("Éditeur (essai %d) : %s" % [attempt + 1, message.dialog_text])
				message.hide()
	if gi.light_data == null:
		return "!La cuisson n'a rien produit (voir les erreurs ci-dessus)"
	_keep_room_users(gi.light_data, props)
	ResourceSaver.save(gi.light_data, output)
	return ("Lumière cuite : %s (%d utilisateurs, %.0f s)" % [output,
		gi.light_data.get_user_count(), (Time.get_ticks_msec() - started) / 1000.0])


## Attend que l'éditeur ait fini de parcourir et de réimporter : une texture vue pour la première
## fois en 3D est réimportée, et une cuisson qui finit pendant un import échoue (4 min perdues).
## Calme = 5 s sans import [D], une minute au plus.
func _settle() -> void:
	var files := EditorInterface.get_resource_filesystem()
	if not files.resources_reimported.is_connected(_on_reimported):
		files.resources_reimported.connect(_on_reimported)
	var waited := 0.0
	while waited < 60.0:
		await get_tree().create_timer(0.5).timeout
		waited += 0.5
		var quiet := (Time.get_ticks_msec() - _last_import) / 1000.0
		if not files.is_scanning() and quiet >= 5.0 and waited >= 8.0:
			break


func _on_reimported(_resources: PackedStringArray) -> void:
	_last_import = Time.get_ticks_msec()


## Réglages de la cuisson depuis `lumiere_cuite` (valeurs [D] du lieu).
func _configure(gi: LightmapGI, spec: Dictionary) -> void:
	gi.quality = {"bas": LightmapGI.BAKE_QUALITY_LOW, "moyen": LightmapGI.BAKE_QUALITY_MEDIUM,
		"haut": LightmapGI.BAKE_QUALITY_HIGH}.get(str(spec.get("qualite", "moyen")),
		LightmapGI.BAKE_QUALITY_MEDIUM)
	gi.bounces = int(spec.get("rebonds", 3))
	gi.bounce_indirect_energy = float(spec.get("energie_rebonds", 1.0))
	gi.texel_scale = float(spec.get("densite", 1.0))
	gi.max_texture_size = int(spec.get("taille_max", 2048))
	gi.directional = false
	gi.interior = true
	gi.use_denoiser = true
	# Personnages et objets gardent la lumière ambiante en jeu ([BakedLight]) : pas de sondes.
	gi.generate_probes_subdiv = LightmapGI.GENERATE_PROBES_DISABLED
	var fill: Dictionary = spec.get("ambiance", {})
	if not fill.is_empty():
		gi.interior = false
		gi.environment_mode = LightmapGI.ENVIRONMENT_MODE_CUSTOM_COLOR
		gi.environment_custom_color = Color(str(fill.get("couleur", "33434d")))
		gi.environment_custom_energy = float(fill.get("energie", 1.0))


## Ciel du moment d'un lieu en plein air ([SkyProfile] au niveau haut), vide pour un intérieur.
func _sky(layout: RoomLayout, moment: String) -> Dictionary:
	if not BakedLight.by_moment(layout):
		return {}
	var climate: Dictionary = layout.data.get("climat", {})
	var conditions := PlaceClimate.conditions(ClimateCatalog.shared(), climate,
		{"moment": moment})
	if conditions.is_empty() or bool(conditions.interieur):
		return {}
	var profile := SkyProfile.build(conditions, "haut")
	print("Ciel : %s, ambiance %s" % [profile.moment, (profile.ambiance as Color).to_html(false)])
	return profile


## Soleil (ou lune) du moment, comme en jeu ([ClimateSky]) : sa lumière directe reste vivante en
## jeu (ombres nettes), seul son rebond est cuit.
func _add_sun(place: Node3D, sky: Dictionary) -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Soleil"
	sun.light_color = sky.soleil_couleur
	sun.light_energy = sky.soleil_energie
	sun.rotation_degrees = sky.soleil_rotation
	sun.shadow_enabled = true
	sun.light_bake_mode = Light3D.BAKE_DYNAMIC
	place.add_child(sun)


## Lueur de nuit : en jeu, la lumière ambiante (bleutée) ne touche plus les surfaces cuites. Des
## lumières de remplissage, présentes seulement pendant la cuisson, la remplacent : une grille de
## lumières douces sous le plafond, cuites en entier (directe et rebonds), qui assombrissent
## naturellement les coins et le dessous des objets.
func _add_fill(place: Node3D, layout: RoomLayout, fill: Dictionary) -> void:
	if fill.is_empty():
		return
	var grid: Array = fill.get("grille", [2, 4])
	var color_energy := BakedLight.fill_light(layout)
	print("Remplissage : %s × %.2f" % [color_energy[0].to_html(false), color_energy[1]])
	var height := float(fill.get("hauteur", layout.size.y * 0.7))
	for i in int(grid[0]):
		for j in int(grid[1]):
			var light := OmniLight3D.new()
			light.name = "Remplissage%d_%d" % [i, j]
			light.light_bake_mode = Light3D.BAKE_STATIC
			light.light_color = color_energy[0]
			light.light_energy = color_energy[1]
			light.omni_range = float(fill.get("portee", 12.0))
			light.omni_attenuation = 0.6
			light.light_size = 1.0
			light.position = Vector3(
				(float(i) + 0.5) / float(grid[0]) * layout.size.x - layout.size.x / 2.0,
				height, (float(j) + 0.5) / float(grid[1]) * layout.size.z - layout.size.z / 2.0)
			place.add_child(light)


## Les objets peints reçoivent une copie de leur maillage dépliée en UV2 : ils font de l'ombre
## et renvoient la lumière pendant la cuisson. Rend leurs chemins depuis la lumière cuite.
func _unwrap_props(place: Node3D) -> Array[String]:
	var paths: Array[String] = []
	for node in place.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh.gi_mode != GeometryInstance3D.GI_MODE_STATIC or not mesh.mesh is ArrayMesh \
				or BakedLight.has_uv2(mesh.mesh):
			continue
		var copy := (mesh.mesh as ArrayMesh).duplicate() as ArrayMesh
		if copy.lightmap_unwrap(mesh.global_transform, 0.2) != OK:
			mesh.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
			continue
		mesh.mesh = copy
		paths.append("../" + str(place.get_path_to(mesh)))
	return paths


## Retire des utilisateurs de la carte les objets peints (en jeu, leurs maillages n'ont pas d'UV2).
func _keep_room_users(data: LightmapGIData, props: Array[String]) -> void:
	var kept: Array = []
	var users: Array = data.get("user_data")
	# user_data : par utilisateur, chemin, échelle UV (Rect2), tranche, sous-instance.
	for i in range(0, users.size(), 4):
		if not str(users[i]) in props:
			kept.append_array(users.slice(i, i + 4))
	data.clear_users()
	data.set("user_data", kept)


## Bouton « Bake Lightmaps » de l'éditeur. Son texte suit la langue de l'éditeur, et en français
## « Précalculer » désigne aussi les boutons de navigation : on le reconnaît à son greffon.
func _bake_button() -> Button:
	for node in EditorInterface.get_base_control().find_children("*", "Button", true, false):
		var button := node as Button
		for link: Dictionary in button.pressed.get_connections():
			var owner_object: Object = (link.callable as Callable).get_object()
			if owner_object != null and owner_object.get_class() == "LightmapGIEditorPlugin":
				return button
	return null
