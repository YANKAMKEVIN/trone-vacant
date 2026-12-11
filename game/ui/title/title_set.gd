class_name TitleSet
extends RefCounted
## Mise en scène de l'écran titre (`data/ui/titre.json`, « scene ») ajoutée à la vraie salle du
## trône : les jumeaux de dos devant le trône vide, un rayon de lune froid qui tombe sur le
## trône ([LightShafts], masqué comme les autres aux niveaux sans `light_shafts`) et des braises
## qui montent des braseros. Rien d'inventé : les modèles et le rayon sont ceux du jeu.

## Couleur des braises [D] (BRAISE des jetons, plus chaude).
const EMBER_COLOR := Color("ff9a3c")


## Ajoute la mise en scène [param spec] sous [param parent] (nœud « MiseEnScene ») ; le rend.
static func build(spec: Dictionary, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "MiseEnScene"
	parent.add_child(root)
	for raw: Variant in spec.get("jumeaux", []):
		var twin := place_character(raw as Dictionary)
		if twin != null:
			root.add_child(twin)
	var beam: Dictionary = spec.get("rayon", {})
	if not beam.is_empty():
		var shaft := LightShafts.place(beam)
		shaft.name = "RayonTrone"
		root.add_child(shaft)
	var embers: Dictionary = spec.get("braises", {})
	if int(embers.get("nombre", 0)) > 0:
		root.add_child(_embers(embers))
	return root


## Un personnage posé : `id` (data/personnages/modeles.json), `position` [x, y, z],
## `yaw_deg` (0 = regarde vers le trône, −z). Sans modèle : null (règle 10, pas de faux corps).
static func place_character(entry: Dictionary) -> CharacterModel:
	var body := CharacterModel.create(str(entry.get("id", "")), {})
	if body == null:
		return null
	var at: Array = entry.get("position", [0.0, 0.0, 0.0])
	body.position = Vector3(float(at[0]), float(at[1]), float(at[2]))
	body.rotation.y = deg_to_rad(float(entry.get("yaw_deg", 0.0)))
	return body


## Braises : `centre` et `etendue` [x, y, z] de la boîte d'émission, `nombre` de grains.
static func _embers(spec: Dictionary) -> CPUParticles3D:
	var c: Array = spec.get("centre", [0.0, 0.5, 0.0])
	var e: Array = spec.get("etendue", [5.0, 0.5, 8.0])
	var p := CPUParticles3D.new()
	p.name = "Braises"
	p.amount = int(spec.get("nombre", 0))
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.position = Vector3(float(c[0]), float(c[1]), float(c[2]))
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(float(e[0]), float(e[1]), float(e[2]))
	p.direction = Vector3(0, 1, 0)
	p.spread = 25.0
	p.gravity = Vector3(0.05, 0.12, 0)
	p.initial_velocity_min = 0.15
	p.initial_velocity_max = 0.45
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	var fade := Gradient.new()
	fade.set_color(0, Color(EMBER_COLOR, 0.0))
	fade.set_color(1, Color(EMBER_COLOR, 0.0))
	fade.add_point(0.15, Color(EMBER_COLOR, 1.0))
	fade.add_point(0.6, Color(EMBER_COLOR.darkened(0.2), 0.8))
	p.color_ramp = fade
	var quad := QuadMesh.new()
	quad.size = Vector2(0.06, 0.06)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	p.mesh = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
