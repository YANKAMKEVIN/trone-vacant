class_name SkinLook
extends RefCounted
## Charte des peaux (docs/tech/peaux.md) : pose le matériau de personnage
## (`character_skin.gdshader`) sur le modèle d'un personnage déclaré dans
## `data/personnages/peau.json`, et tient le brouillard des personnages à jour (paramètres
## globaux `perso_brouillard*`, déclarés dans project.godot).
## Personnage absent des données ou sans masque : son matériau d'origine reste (règle : jamais
## de faux rendu).

const PATH: String = "res://data/personnages/peau.json"
const SHADER_PATH: String = "res://game/characters/character_skin.gdshader"
## Mèches plates peintes (matériau « coiffure_cartes ») : vues des deux côtés, découpées.
const CARDS_SHADER_PATH: String = "res://game/characters/character_hair_cards.gdshader"
const HAIR_CARDS_MATERIAL: String = "coiffure_cartes"
## Noms des lumières de personnage sur la caméra (le remplissage porte le nom de celui de
## [FollowCamera], pour ne jamais le doubler).
const RIM_NAME: String = "LumiereContour"
const FILL_NAME: String = "LumierePersonnage"
const FOG_COLOR: StringName = &"perso_brouillard"
const FOG_HEIGHT: StringName = &"perso_brouillard_hauteur"
## Nœud de la coiffure en pièce à part (tools/assets/coiffure_a_part.py) : toute sa surface
## prend la matière des cheveux (masque vert plein, docs/tech/peaux.md).
const HAIR_NODE: String = "Coiffure"
## Nœud du visage HD en pièce à part (tools/assets/visage/visage_hd.py, lot B3) : sa carte UV
## est la sienne, il prend le masque `masque_visage` du personnage.
const FACE_NODE: String = "Visage"
## Préfixe des matériaux de la coiffure HD en mèches (docs/tech/coiffure.md) : contour et
## velours ramenés (`meches`).
const HD_HAIR_MATERIAL: String = "coiffure"
## Matériau du crâne sous une coiffure d'un bloc (style « maillage ») : de la peau (masque rouge
## plein), sur laquelle le dégradé de la coiffure se fond.
const SCALP_MATERIAL: String = "crane_peau"
## Nœud du buste HD (tools/assets/visage/buste_hd.py, tenues de près) : sa carte UV est la
## sienne, il prend le masque `masque_buste` du personnage.
const BUST_NODE: String = "Buste"

static var _data: Dictionary = {}
static var _shader: Shader
static var _cards_shader: Shader
static var _fog_frame: int = -1
static var _rim: DirectionalLight3D
## Matériaux déjà faits, par personnage et texture : partagés entre les corps d'un même
## personnage, et gardés en vie au-delà d'un corps libéré (le serveur de rendu relit encore les
## matériaux d'une instance pendant sa libération).
static var _materials: Dictionary = {}
## Masque « tout cheveux » (vert plein) de la pièce de coiffure, fait une fois.
static var _hair_mask: Texture2D
## Masques unis par couleur (flat_mask).
static var _flat_masks: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Entrée du personnage [param character_id], ou {}.
static func entry_of(character_id: String) -> Dictionary:
	var found: Variant = data().get("personnages", {}).get(character_id, {})
	return found if found is Dictionary else {}


## Vrai si [param character_id] a son masque de peau, ou ses matières de peau nommées (la charte
## s'applique).
static func has_skin(character_id: String) -> bool:
	var entry := entry_of(character_id)
	if entry.is_empty():
		return false
	return not skin_materials(entry).is_empty() or ResourceLoader.exists(str(entry.get("masque", "")))


## Matières de peau nommées de [param entry] (`matieres_peau`, modèle fait de pièces séparées,
## tools/assets/mpfb/) : chaque pièce a sa propre carte UV, aucun masque commun ne peut servir ;
## une surface dont la matière est dans la liste est de la peau, une matière de `matieres_cheveux`
## prend la matière des cheveux, toute autre est du tissu.
static func skin_materials(entry: Dictionary) -> Array:
	var found: Variant = entry.get("matieres_peau", [])
	return found if found is Array else []


## Remplace le matériau de chaque maillage de [param model] par celui de la charte. Rend le
## nombre de surfaces habillées (0 si le personnage n'est pas dans la charte).
static func apply(model: Node, character_id: String) -> int:
	if not has_skin(character_id):
		return 0
	var entry := entry_of(character_id)
	var by_material := skin_materials(entry)
	var mask: Texture2D = null if not by_material.is_empty() else load(str(entry.masque))
	var face_mask: Texture2D = face_mask_of(entry)
	var count := 0
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(surface)
			var albedo := _albedo_of(source)
			if albedo == null:
				continue
			var hair := String(mesh.name) == HAIR_NODE
			var face := String(mesh.name) == FACE_NODE
			var bust := String(mesh.name) == BUST_NODE
			var strands := hair and is_hd_hair(source)
			var cards := strands and is_hair_cards(source)
			var key := "%s|%s|%s|%s|%s|%s|%s" % [character_id, albedo.get_rid().get_id(), hair, face, strands, bust, cards]
			if not _materials.has(key):
				var surface_mask := mask
				if not by_material.is_empty():
					var nom := source.resource_name if source != null else ""
					var strands: Array = entry.get("matieres_cheveux", [])
					surface_mask = flat_mask(Color(1.0, 0.0, 0.0) if nom in by_material
						else Color(0.0, 1.0, 0.0) if nom in strands else Color(0.0, 0.0, 0.0))
				elif hair and source != null and source.resource_name == SCALP_MATERIAL:
					surface_mask = flat_mask(Color(1.0, 0.0, 0.0))
				elif hair:
					surface_mask = hair_mask()
				elif face:
					surface_mask = face_mask
				elif bust:
					surface_mask = face_mask_of(entry, "masque_buste")
				_materials[key] = material_for(entry, albedo, surface_mask, cards)
				if strands:
					(_materials[key] as ShaderMaterial).set_shader_parameter("meches", 1.0)
			mesh.set_surface_override_material(surface, _materials[key])
			count += 1
	return count


## Vrai si [param material] est une surface de la coiffure HD en mèches modélisées
## (tools/assets/coiffure/coiffure_hd.py : matériaux « coiffure » et « coiffure_ras »).
static func is_hd_hair(material: Material) -> bool:
	return material != null and material.resource_name.begins_with(HD_HAIR_MATERIAL)


## Vrai si [param material] est la surface des mèches plates peintes (texture avec transparence).
static func is_hair_cards(material: Material) -> bool:
	return material != null and material.resource_name == HAIR_CARDS_MATERIAL


## Masque d'une pièce HD de [param entry] ([param key] : `masque_visage` ou `masque_buste`), ou un masque noir (tissu partout :
## jamais le masque du corps, dont la carte UV n'est pas celle du visage).
static func face_mask_of(entry: Dictionary, key: String = "masque_visage") -> Texture2D:
	var path := str(entry.get(key, ""))
	if path != "" and ResourceLoader.exists(path):
		return load(path)
	var image := Image.create(4, 4, false, Image.FORMAT_RGB8)
	return ImageTexture.create_from_image(image)


## Masque de la pièce de coiffure : vert plein (cheveux partout, aucune peau).
static func hair_mask() -> Texture2D:
	if _hair_mask == null:
		_hair_mask = flat_mask(Color(0.0, 1.0, 0.0))
	return _hair_mask


## Masque uni de couleur [param color] (rouge : peau, vert : cheveux), fait une fois par couleur.
static func flat_mask(color: Color) -> Texture2D:
	var key := color.to_html(false)
	if not _flat_masks.has(key):
		var image := Image.create(4, 4, false, Image.FORMAT_RGB8)
		image.fill(color)
		_flat_masks[key] = ImageTexture.create_from_image(image)
	return _flat_masks[key]


## Matériau de la charte pour une texture [param albedo] et un masque [param mask].
static func material_for(entry: Dictionary, albedo: Texture2D, mask: Texture2D,
		cards: bool = false) -> ShaderMaterial:
	if _shader == null:
		_shader = load(SHADER_PATH)
		_cards_shader = load(CARDS_SHADER_PATH)
	var material := ShaderMaterial.new()
	material.shader = _cards_shader if cards else _shader
	material.set_shader_parameter("albedo_texture", albedo)
	material.set_shader_parameter("masque_peau", mask)
	var common: Dictionary = data().get("matiere", {})
	for key: String in common:
		var value: Variant = common[key]
		material.set_shader_parameter(key, Color(value) if value is String else float(value))
	material.set_shader_parameter("teinte_cible", Color(tone(str(entry.get("cible", "")),
		str(entry.get("mesuree", "603520")))))
	material.set_shader_parameter("correction", float(entry.get("correction", 0.0)))
	return material


## Couleur (hexadécimal) de la teinte [param name] de la palette, ou [param fallback].
static func tone(name: String, fallback: String) -> String:
	return str(data().get("teintes", {}).get(name, fallback))


## Recopie le brouillard de l'environnement de [param viewport] pour les personnages (une fois
## par image, quel que soit le nombre de personnages qui l'appellent).
static func sync_fog(viewport: Viewport) -> void:
	var frame := Engine.get_process_frames()
	if frame == _fog_frame or viewport == null:
		return
	_fog_frame = frame
	ensure_rig(viewport.get_camera_3d())
	var values := fog_values(_environment_of(viewport))
	RenderingServer.global_shader_parameter_set(FOG_COLOR, values[0])
	RenderingServer.global_shader_parameter_set(FOG_HEIGHT, values[1])


## Pose sur [param camera] les lumières des personnages : le contour (une seule lumière
## directionnelle dans tout le jeu, qui suit la caméra active : deux contours se verraient de
## face), et un remplissage si la caméra n'en a pas.
static func ensure_rig(camera: Camera3D) -> void:
	if camera == null:
		return
	var rig: Dictionary = data().get("lumieres", {})
	var layer := 1 << (CharacterModel.CHARACTER_LAYER - 1)
	var rim_data: Dictionary = rig.get("contour", {})
	if not rim_data.is_empty() and (not is_instance_valid(_rim) or _rim.get_parent() != camera):
		if not is_instance_valid(_rim):
			_rim = _make_rim(rim_data, layer)
		if _rim.get_parent() != null:
			_rim.get_parent().remove_child(_rim)
		camera.add_child(_rim)
	var fill_data: Dictionary = rig.get("remplissage", {})
	if not fill_data.is_empty() and not camera.has_node(FILL_NAME):
		var fill := OmniLight3D.new()
		fill.name = FILL_NAME
		fill.light_color = Color(str(fill_data.get("color", "ffffff")))
		fill.light_energy = float(fill_data.get("energy", 0.6))
		fill.omni_range = float(fill_data.get("range", 9.0))
		fill.position.y = float(fill_data.get("height", 1.5))
		fill.light_cull_mask = layer
		fill.shadow_enabled = false
		camera.add_child(fill)


## Élargit le remplissage de [param camera] pour le combat (`remplissage.combat`) : les
## combattants du fond de scène sont loin de la caméra et restaient des silhouettes noires.
static func widen_fill_for_combat(camera: Camera3D) -> void:
	ensure_rig(camera)
	var fill := camera.get_node_or_null(FILL_NAME) as OmniLight3D
	var wide: Dictionary = data().get("lumieres", {}).get("remplissage", {}).get("combat", {})
	if fill == null or wide.is_empty():
		return
	fill.light_energy = maxf(fill.light_energy, float(wide.get("energy", fill.light_energy)))
	fill.omni_range = maxf(fill.omni_range, float(wide.get("range", fill.omni_range)))


static func _make_rim(rim_data: Dictionary, layer: int) -> DirectionalLight3D:
	var rim := DirectionalLight3D.new()
	rim.name = RIM_NAME
	rim.light_color = Color(str(rim_data.get("color", "ffb877")))
	rim.light_energy = float(rim_data.get("energy", 0.9))
	rim.light_cull_mask = layer
	rim.shadow_enabled = false
	# La lumière voyage de derrière les personnages vers la caméra (+z de la caméra), en descendant.
	var down := tan(deg_to_rad(float(rim_data.get("inclinaison_deg", 35.0))))
	rim.basis = Basis.looking_at(Vector3(0, -down, 1).normalized(), Vector3.UP)
	return rim


## [couleur et densité, hauteur] du brouillard de [param environment] (zéro sans brouillard).
static func fog_values(environment: Environment) -> Array[Vector4]:
	if environment == null or not environment.fog_enabled:
		return [Vector4.ZERO, Vector4.ZERO]
	var c := environment.fog_light_color * environment.fog_light_energy
	var height_on := 1.0 if environment.fog_height_density > 0.0 else 0.0
	return [Vector4(c.r, c.g, c.b, environment.fog_density),
		Vector4(environment.fog_height, environment.fog_height_density, height_on, 0.0)]


static func _environment_of(viewport: Viewport) -> Environment:
	var camera := viewport.get_camera_3d()
	if camera != null and camera.environment != null:
		return camera.environment
	var world := viewport.find_world_3d()
	if world == null:
		return null
	return world.environment if world.environment != null else world.fallback_environment


static func _albedo_of(material: Material) -> Texture2D:
	if material is BaseMaterial3D:
		return (material as BaseMaterial3D).albedo_texture
	if material is ShaderMaterial:
		return (material as ShaderMaterial).get_shader_parameter("albedo_texture")
	return null
