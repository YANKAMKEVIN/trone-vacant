class_name SurfaceMaterial
extends RefCounted
## Matériaux peints de l'architecture d'une salle (sol, pierre, tapis), lus dans la section
## « surfaces » d'un lieu. La texture est projetée en coordonnées du monde (triplanaire) : la
## même taille de dalle ou de brique sur toutes les faces, sans dépendre des UV des volumes.
## `clarte` éclaircit une peinture trop sombre au-delà de sa teinte (1 : telle que peinte).

## Taille d'une tuile de texture en mètres si le lieu ne la donne pas [D].
const DEFAULT_TILE_M: float = 2.0
## Cartes de matière posées à côté d'une peinture (tools/assets/relief.py).
const RELIEF_NORMAL: String = "_normal.jpg"
const RELIEF_ROUGHNESS: String = "_rugosite.jpg"


## Matériau d'une surface : la texture de [param spec] si elle existe, sinon la couleur
## [param fallback_hex] (lieu sans texture, ou fichier manquant).
static func build(spec: Dictionary, fallback_hex: String, metallic: float = 0.0,
		roughness: float = 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(fallback_hex)
	material.metallic = metallic
	material.roughness = float(spec.get("roughness", roughness))
	var texture := _texture(str(spec.get("albedo", "")))
	if texture == null:
		return material
	material.albedo_color = Color(str(spec.get("tint", "ffffff")))
	if spec.has("clarte"):
		material.albedo_color = Color(material.albedo_color * float(spec.clarte), 1.0)
	material.albedo_texture = texture
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 8.0
	material.uv1_scale = scale_for(spec, texture.get_size())
	var offset: Array = spec.get("offset", [0.0, 0.0, 0.0])
	material.uv1_offset = Vector3(offset[0], offset[1], offset[2])
	if spec.has("plages"):
		_add_stains(material, spec.plages)
	_add_relief(material, str(spec.albedo), float(spec.get("relief", 1.0)))
	return material


## Grandes plages usées par-dessus la peinture (`plages` : {albedo, tile_m}) : une seconde texture,
## très large, module la première ; le motif d'un grand sol ne se compte plus. Absente par défaut.
static func _add_stains(material: StandardMaterial3D, stains: Dictionary) -> void:
	material.detail_enabled = true
	material.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	material.detail_albedo = _texture(str(stains.albedo))
	material.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	material.uv2_triplanar = true
	material.uv2_world_triplanar = true
	material.uv2_scale = Vector3.ONE / maxf(float(stains.get("tile_m", 14.0)), 0.01)
	material.uv2_offset = Vector3(0.37, 0.0, 0.61)


## Matière en relief : la carte de relief `<texture>_normal.jpg` et la rugosité
## `<texture>_rugosite.jpg` posées à côté de la peinture (tools/assets/relief.py) ;
## « relief » règle la profondeur (0 : surface lisse). Sans ces fichiers, rien ne change.
static func _add_relief(material: StandardMaterial3D, albedo: String, depth: float) -> void:
	if depth <= 0.0:
		return
	var base := albedo.get_basename()
	var normal := _texture(base + RELIEF_NORMAL)
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
		material.normal_scale = depth
	var rough := _texture(base + RELIEF_ROUGHNESS)
	if rough != null:
		material.roughness_texture = rough
		material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		# La carte module la rugosité du lieu (blanc = la valeur donnée).
		material.roughness = minf(material.roughness / 0.8, 1.0)


## Répétitions par mètre : « tile_m » est la largeur d'une tuile ; une texture non carrée
## garde ses proportions (sa hauteur en mètres suit son rapport hauteur / largeur).
static func scale_for(spec: Dictionary, pixels: Vector2) -> Vector3:
	var tile := maxf(float(spec.get("tile_m", DEFAULT_TILE_M)), 0.01)
	var ratio := pixels.y / pixels.x if pixels.x > 0.0 else 1.0
	var across := 1.0 / tile
	var along := 1.0 / (tile * ratio)
	return Vector3(across, along, along)


static func _texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D
