class_name KitWind
extends RefCounted
## Pièces de la science du vent (Hautes Savanes), modelées dans Blender (`tools/blender/savanes.py`,
## exportées par `jeu_savanes.py`) et posées avec les autres `batisses` ([KitBuildings]).
##
## - `case_fleur` : case de terre dont le toit s'ouvre autour d'un cristal ;
## - `grenier_vent` : grenier porté par le vent au-dessus de son socle ;
## - `tour_voiles` : tour à trois étages de voiles, repère visible de loin ;
## - `lampe_vent` : lampe de chemin au cristal suspendu.
##
## `taille` = [largeur, profondeur, hauteur] : seule la largeur compte, la pièce garde ses
## proportions. Les nœuds mobiles vivent par [WindMotion].

const TYPES: PackedStringArray = ["case_fleur", "grenier_vent", "tour_voiles", "lampe_vent"]
## Objets sans ombre de contact ni cailloux au pied ([FootingDetail]).
const LIGHT: PackedStringArray = ["lampe_vent"]
const DIR: String = "res://assets/decor/savanes/%s.glb"
const SHADER: Shader = preload("res://game/world/wind_kit.gdshader")
const GRAIN: String = "res://assets/decor/chapitre1/textures/monts_terre.jpg"
## Largeur au sol de chaque pièce telle que modelée (m), et rayon et hauteur de sa collision.
const SHAPES := {
	"case_fleur": {"largeur": 5.5, "rayon": 2.75, "hauteur": 2.8},
	"grenier_vent": {"largeur": 3.0, "rayon": 1.5, "hauteur": 2.4},
	"tour_voiles": {"largeur": 3.0, "rayon": 1.4, "hauteur": 6.0},
	"lampe_vent": {"largeur": 0.3, "rayon": 0.14, "hauteur": 1.5},
}

## Au-delà, les anneaux et les lampes ne font plus qu'un point à l'écran : on ne les dessine pas (m) [D].
const DETAIL_REACH: float = 75.0

static var _material: ShaderMaterial


static func build(body: StaticBody3D, kind: String, size: Vector3, m: Dictionary) -> void:
	var shape: Dictionary = SHAPES[kind]
	var ratio := size.x / float(shape.largeur)
	var model := (load(model_path(kind)) as PackedScene).instantiate() as Node3D
	model.name = "Piece"
	model.scale = Vector3.ONE * ratio
	body.add_child(model)
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var straw := str(mesh.name).ends_with("paille")
		if str(mesh.get_parent().name).begins_with("tourne_"):
			mesh.add_to_group(TrailDressing.DENSE_GROUP)
			# Les voiles de la tour restent visibles de loin : c'est un repère.
			if kind != "tour_voiles":
				mesh.visibility_range_end = DETAIL_REACH
		if kind == "lampe_vent":
			mesh.visibility_range_end = DETAIL_REACH
		mesh.material_override = straw_material(m.chaume) if straw else material()
	var motion := WindMotion.new()
	motion.name = "Vent"
	motion.setup(model, hash(body.name))
	body.add_child(motion)
	if kind == "lampe_vent":
		body.add_to_group(TrailDressing.DENSE_GROUP)
	KitVillage._cylinder_collider(body, float(shape.rayon) * ratio, float(shape.hauteur) * ratio)


## Version détaillée au niveau haut, comme les personnages ([ModelVariants]).
static func model_path(kind: String) -> String:
	return ModelVariants.pick(DIR % kind, Graphics.model_detail())


## Matière partagée par toutes les pièces : un seul réglage d'énergie pour tout le lieu.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_material.set_shader_parameter("grain", load(GRAIN))
	return _material


## Chaume du lieu, vu des deux côtés (les pétales du toit n'ont pas d'épaisseur au niveau moyen) et
## projeté comme sur les autres toits.
static func straw_material(thatch: StandardMaterial3D) -> StandardMaterial3D:
	if thatch.has_meta("vent"):
		return thatch.get_meta("vent")
	var straw := thatch.duplicate() as StandardMaterial3D
	straw.cull_mode = BaseMaterial3D.CULL_DISABLED
	thatch.set_meta("vent", straw)
	return straw


## Énergie de la province : 1 = vivante, 0 = éteinte.
static func set_energy(value: float) -> void:
	material().set_shader_parameter("energie", clampf(value, 0.0, 1.0))
