class_name SurfaceMaterial
extends RefCounted
## Matériaux peints de l'architecture d'une salle (sol, pierre, tapis), lus dans la section
## « surfaces » d'un lieu. La texture est projetée en coordonnées du monde (triplanaire) : la
## même taille de dalle ou de brique sur toutes les faces, sans dépendre des UV des volumes.

## Taille d'une tuile de texture en mètres si le lieu ne la donne pas [D].
const DEFAULT_TILE_M: float = 2.0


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
	material.albedo_texture = texture
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 8.0
	material.uv1_scale = scale_for(spec, texture.get_size())
	var offset: Array = spec.get("offset", [0.0, 0.0, 0.0])
	material.uv1_offset = Vector3(offset[0], offset[1], offset[2])
	return material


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
