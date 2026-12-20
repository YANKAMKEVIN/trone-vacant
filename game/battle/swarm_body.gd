class_name SwarmBody
extends Node3D
## Corps d'une nuée en combat (moustiques, fourmis rouges) : des centaines d'insectes en une seule
## passe de rendu ([MultiMeshInstance3D]), animés par `swarm.gdshader` sans script par insecte.
## Réglages dans `data/battle/nuees.json` (clé = « figure » du combattant). Pas d'entrée : [method
## create] rend null et l'appelant garde son volume neutre (règle 10).

const PATH: String = "res://data/battle/nuees.json"
const SHADER: Shader = preload("res://game/battle/swarm.gdshader")
## Graine fixe : la même nuée a toujours la même forme (captures et tests reproductibles).
const SEED: int = 4021

static var _entries: Dictionary = {}

var id: String = ""
var entry: Dictionary = {}
var cloud: MultiMeshInstance3D
var material: ShaderMaterial


static func entry_of(figure_id: String) -> Dictionary:
	if _entries.is_empty():
		_entries = DataFile.load_dict(PATH)
	var found: Variant = _entries.get(figure_id, {})
	return found if found is Dictionary else {}


static func has(figure_id: String) -> bool:
	return not figure_id.begins_with("_") and not entry_of(figure_id).is_empty()


static func create(figure_id: String) -> SwarmBody:
	if not has(figure_id):
		return null
	var body := SwarmBody.new()
	body.id = figure_id
	body.entry = entry_of(figure_id)
	body.name = figure_id
	body._build()
	return body


## Nombre d'insectes affichés.
func count() -> int:
	return cloud.multimesh.instance_count if cloud != null else 0


## Éclat de coup reçu : la nuée s'allume quelques instants (le voile blanc des corps maillés
## ne suivrait pas le mouvement calculé par le shader).
func flash(seconds: float) -> void:
	material.set_shader_parameter("flash", 1.0)
	get_tree().create_timer(seconds, false).timeout.connect(material.set_shader_parameter.bind("flash", 0.0))


func _build() -> void:
	var heights: Array = entry.get("hauteur", [0.0, 0.0])
	var radius := float(entry.get("rayon", 0.6))
	material = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("mode", 1 if String(entry.get("mode", "vol")) == "sol" else 0)
	material.set_shader_parameter("radius", radius)
	material.set_shader_parameter("h_min", float(heights[0]))
	material.set_shader_parameter("h_max", float(heights[1]))
	material.set_shader_parameter("pace", float(entry.get("vitesse", 1.0)))
	material.set_shader_parameter("body_color", Color(String(entry.get("corps", "2a211c"))))
	material.set_shader_parameter("wing_color", Color(String(entry.get("ailes", "b9c4cc"))))
	material.set_shader_parameter("flash_color", UiTokens.color("BRAISE"))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = SwarmMeshes.insect(String(entry.get("insecte", "moustique")))
	mm.instance_count = int(entry.get("nombre", 100))
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var size := float(entry.get("insecte_m", 0.03))
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(),
				size * rng.randf_range(0.8, 1.2)))
	cloud = MultiMeshInstance3D.new()
	cloud.name = "Nuee"
	cloud.multimesh = mm
	cloud.material_override = material
	cloud.set_layer_mask_value(CharacterModel.CHARACTER_LAYER, true)
	# Le shader déplace les insectes loin du maillage d'origine : boîte de rendu à leur mesure.
	var reach := radius * 1.3 + 0.1
	cloud.custom_aabb = AABB(Vector3(-reach, -0.05, -reach),
			Vector3(reach * 2.0, float(heights[1]) + radius * 0.3 + 0.15, reach * 2.0))
	add_child(cloud)
