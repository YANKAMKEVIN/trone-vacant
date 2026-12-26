class_name RunningWater
extends RefCounted
## Eau vive d'un lieu (lot B2 « eau vive ») : ruisseaux, canaux et torrents qui coulent
## (section `ruisseaux`), eaux posées des marais et des rizières (section `nappes`). Un appel de
## dessin par ligne, sans texture : le courant, les rides, l'écume des rives et les ronds de
## pluie sont calculés dans le shader. Décor seul, sans collision (les bords du tracé et les
## bâtisses retiennent le joueur ; la nage garde ses propres zones).
##
## Ruisseau : {id, points: [[x, z] ou [x, z, y], …] (de l'amont vers l'aval), largeur, niveau
## (hauteur au-dessus du sol visible quand un point n'a pas de y), vitesse (m/s), couleur, fond,
## ecume (0..1), pluie (0..1)}.
## Nappe : {id, centre: [x, z], taille: [largeur, profondeur], y, yaw_deg, couleur, fond, pluie,
## opacite}. Les deux : ciel (couleur du ciel reflété), reflet (sa force, 0..1),
## lune {astre_deg [hauteur, cap], force, demi_angle_deg (largeur)} (traînée de lune sur l'eau),
## eclat (reflet des lumières, 0..1).

const SHADER := "res://game/world/running_water.gdshader"
## Valeurs par défaut [D] : eau verte de rivière claire, fond sombre, courant de marche lente.
const DEFAULT_COLOR := "6fa8a0"
const DEFAULT_DEEP := "1f4a4a"
const DEFAULT_SPEED: float = 0.9
const DEFAULT_LIFT: float = 0.5


## Ajoute l'eau du lieu sous [param root] ; rend le nœud « EauVive » (vide si aucune).
static func build(layout: RoomLayout, root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "EauVive"
	root.add_child(node)
	var ground := func(x: float, z: float) -> float: return visible_ground(layout, x, z)
	for spec: Dictionary in layout.data.get("ruisseaux", []):
		var points := WaterRibbon.samples(spec.get("points", []),
			float(spec.get("niveau", DEFAULT_LIFT)), ground)
		var arrays := WaterRibbon.strip(points, float(spec.get("largeur", 2.0)))
		node.add_child(_instance(str(spec.get("id", "ruisseau")), arrays, spec, true))
	for spec: Dictionary in layout.data.get("nappes", []):
		node.add_child(_instance(str(spec.get("id", "nappe")), WaterRibbon.sheet(spec), spec, false))
	return node


## Hauteur du sol que l'on voit (fond des ravins compris) ; 0 dans un lieu sans tracé.
static func visible_ground(layout: RoomLayout, x: float, z: float) -> float:
	if layout.trail == null:
		return 0.0
	var field := layout.field()
	return field.sample(field.ground, Vector2(x, z))


static func _instance(id: String, arrays: Dictionary, spec: Dictionary, flowing: bool) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	var vertices: PackedVector3Array = arrays.vertices
	var normals := PackedVector3Array()
	normals.resize(vertices.size())
	normals.fill(Vector3.UP)
	var surface := []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_TEX_UV] = arrays.uv
	surface[Mesh.ARRAY_TEX_UV2] = arrays.uv2
	surface[Mesh.ARRAY_INDEX] = arrays.indices
	if not vertices.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	var instance := MeshInstance3D.new()
	instance.name = id
	instance.mesh = mesh
	instance.material_override = material(spec, flowing)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


## Matériau d'une ligne d'eau (partagé par la section : ruisseau ou nappe).
static func material(spec: Dictionary, flowing: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER)
	m.set_shader_parameter("shallow", Color(str(spec.get("couleur", DEFAULT_COLOR))))
	m.set_shader_parameter("deep", Color(str(spec.get("fond", DEFAULT_DEEP))))
	m.set_shader_parameter("speed", float(spec.get("vitesse", DEFAULT_SPEED)) if flowing else 0.0)
	m.set_shader_parameter("foam", float(spec.get("ecume", 0.5 if flowing else 0.0)))
	m.set_shader_parameter("rain", float(spec.get("pluie", 0.0)))
	m.set_shader_parameter("opacity", float(spec.get("opacite", 0.9)))
	m.set_shader_parameter("banks", 1.0 if flowing else 0.0)
	# Eau de nuit : le ciel reflété et sa force, sinon ceux du plein jour (valeurs du shader).
	if spec.has("ciel"):
		m.set_shader_parameter("sky_tint", Color(str(spec.ciel)))
	if spec.has("reflet"):
		m.set_shader_parameter("sheen", float(spec.reflet))
	if spec.has("lune"):
		m.set_shader_parameter("moon_direction", PlaceSky.star(spec.lune.astre_deg))
		m.set_shader_parameter("moon_path", float(spec.lune.force))
		if spec.lune.has("demi_angle_deg"):
			m.set_shader_parameter("moon_edge", cos(deg_to_rad(float(spec.lune.demi_angle_deg))))
	if spec.has("eclat"):
		m.set_shader_parameter("glint", float(spec.eclat))
	return m


## Ronds de pluie selon la météo du moment ([param effects] : effets du ciel, famille « pluie ») ;
## une averse en couvre toute l'eau, une pluie fine moins [D].
static func rain(node: Node, effects: Array) -> void:
	var amount := rain_amount(effects)
	if node == null or amount <= 0.0:
		return
	for child in node.get_children():
		var m := (child as MeshInstance3D).material_override as ShaderMaterial
		m.set_shader_parameter("rain", maxf(float(m.get_shader_parameter("rain")), amount))


## Force de la pluie (0..1) d'après la quantité de gouttes des effets « pluie » (900 = averse).
static func rain_amount(effects: Array) -> float:
	var drops := 0.0
	for effect: Dictionary in effects:
		if str(effect.get("famille", "")) == "pluie":
			drops += float(effect.get("quantite", 0.0))
	return clampf(drops / 900.0, 0.0, 1.0)
