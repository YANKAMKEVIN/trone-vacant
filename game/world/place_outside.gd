class_name PlaceOutside
extends RefCounted
## Ce qui se voit autour d'un petit lieu à ciel ouvert (section `dehors`), au-delà de ses murs ou de
## ses limites invisibles : terre, arbres en vrais volumes sur plusieurs plans, bancs de brume,
## forêt peinte tout au fond ([ForestLayers]). L'eau vient de `nappes` ([RunningWater]).
##
## - `terres` : [{centre [x, z], taille [l, p], y, surface}], dalles sans collision ;
## - `bosquets` : [{id, piece, points [[x, z, tour (°), taille]] ou un semis (`centre`, `taille`,
##   `nombre`, `hauteur` = tailles [min, max], `graine`, `eviter`), y, loin, ombre, teinte, rayon,
##   dense}] : une pièce modelée des régions ([KitWind.file]) répétée, un appel de dessin par
##   ligne. `rayon` : collision en cylindre au pied de chaque exemplaire (m, à sa taille) ;
##   `loin` : version lointaine ; `finesse` « legere » : jamais la version détaillée du haut ; `dense` : masqué au niveau bas ;
## - `touffes` : mêmes champs de semis, `hauteur` en mètres, `pied` et `pointe` (couleurs) ;
## - `arbres` : arbres d'[EkondoVegetation] (`modele` : fichier de réglages, `teinte`, `arbres` ;
##   `rayon_tronc` : collision) ;
## - `brumes` : {couleur, opacite, nappes: [[x, y, z, largeur, hauteur], …]} ;
## - `lucioles` : {centre [x, y, z], taille [x, y, z], nombre, couleur} ;
## - `foret_peinte` : réglages de [ForestLayers].

const MIST_SHADER: Shader = preload("res://game/world/mist_bank.gdshader")
const MIST_IMAGE: Texture2D = preload("res://assets/fx/brume.webp")
## Hauteur des collisions de tronc [D].
const TRUNK_HEIGHT: float = 4.0


static func build(layout: RoomLayout, root: Node3D, surfaces: Dictionary) -> Node3D:
	var spec: Dictionary = layout.data.get("dehors", {})
	if spec.is_empty():
		return null
	var node := Node3D.new()
	node.name = "Dehors"
	root.add_child(node)
	for ground: Dictionary in spec.get("terres", []):
		node.add_child(_ground(ground, surfaces))
	for grove: Dictionary in spec.get("bosquets", []):
		_grove(layout, grove, node)
	for tufts: Dictionary in spec.get("touffes", []):
		node.add_child(_tufts(layout, tufts))
	if spec.has("arbres"):
		_trees(spec.arbres, node)
	if spec.has("brumes"):
		node.add_child(_mist(spec.brumes))
	for swarm: Dictionary in spec.get("lucioles", []):
		node.add_child(_fireflies(swarm))
	if spec.has("foret_peinte"):
		ForestLayers.build(spec.foret_peinte, node)
	return node


## Emplacements (x, z, tour en radians, taille) d'une ligne : ses points, sinon son semis.
static func spots(spec: Dictionary, layout: RoomLayout = null) -> Array[Vector4]:
	if not spec.has("points"):
		return SceneryScatter.points(spec, layout)
	var out: Array[Vector4] = []
	for p: Array in spec.points:
		out.append(Vector4(p[0], p[1], deg_to_rad(float(p[2])), p[3]))
	return out


static func _ground(spec: Dictionary, surfaces: Dictionary) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(spec.taille[0], spec.taille[1])
	var ground := MeshInstance3D.new()
	ground.name = "Terre"
	ground.mesh = plane
	ground.material_override = SurfaceMaterial.build(surfaces.get(str(spec.surface), {}), "10161a")
	ground.position = Vector3(spec.centre[0], float(spec.get("y", -0.1)), spec.centre[1])
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ground


static func _grove(layout: RoomLayout, spec: Dictionary, root: Node3D) -> void:
	var piece := str(spec.piece)
	var mesh: Mesh
	if bool(spec.get("loin", false)):
		mesh = RegionScatter.far_mesh(piece)
	elif str(spec.get("finesse", "")) == "legere":
		mesh = RegionScatter._only_mesh(KitWind.file(piece))
	else:
		mesh = RegionScatter.piece_mesh(piece)
	var placed := spots(spec, layout)
	var instance := _repeat(layout, mesh, placed, spec)
	instance.material_override = KitWind.material()
	if not bool(spec.get("ombre", false)):
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(instance)
	if spec.has("rayon"):
		for i in placed.size():
			_trunk("%s_%d" % [spec.id, i], Vector2(placed[i].x, placed[i].y),
				float(spec.rayon) * placed[i].w, root)


static func _tufts(layout: RoomLayout, spec: Dictionary) -> MultiMeshInstance3D:
	var material := TrailDressing.grass_material(Color(str(spec.pied)), Color(str(spec.pointe)))
	material.set_shader_parameter("specular_value", 0.1)
	var tufts := _repeat(layout, TrailDressing._tinted(Meadow.tuft_mesh(), material),
		spots(spec, layout), spec)
	tufts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return tufts


static func _repeat(layout: RoomLayout, mesh: Mesh, placed: Array[Vector4],
		spec: Dictionary) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = spec.has("teinte")
	multi.mesh = mesh
	multi.instance_count = placed.size()
	for i in placed.size():
		var p := placed[i]
		var ground := layout.ground_y(p.x, p.y) if not spec.has("y") else float(spec.y)
		multi.set_instance_transform(i, Transform3D(Basis(Vector3.UP, p.z).scaled(Vector3.ONE * p.w),
			Vector3(p.x, ground, p.y)))
		if spec.has("teinte"):
			multi.set_instance_color(i, Color(str(spec.teinte)))
	var instance := MultiMeshInstance3D.new()
	instance.name = str(spec.id)
	instance.multimesh = multi
	if bool(spec.get("dense", false)):
		instance.add_to_group(TrailDressing.DENSE_GROUP)
	return instance


static func _trunk(title: String, at: Vector2, radius: float, root: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = title
	body.position = Vector3(at.x, 0.0, at.y)
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = TRUNK_HEIGHT
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = TRUNK_HEIGHT / 2.0
	body.add_child(collider)
	root.add_child(body)


static func _trees(spec: Dictionary, root: Node3D) -> void:
	var model: Dictionary = DataFile.load_dict(str(spec.modele)).vegetation
	EkondoVegetation.plant(model.merged(spec, true), root)
	for tree: Dictionary in spec.arbres:
		if tree.has("rayon_tronc"):
			_trunk("tronc_" + str(tree.id), Vector2(tree.position[0], tree.position[2]),
				float(tree.rayon_tronc), root)


## Bancs de brume : des nappes douces tournées vers la caméra, un seul appel de dessin.
static func _mist(spec: Dictionary) -> MultiMeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = quad
	multi.instance_count = (spec.nappes as Array).size()
	for i in multi.instance_count:
		var m: Array = spec.nappes[i]
		multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(m[3], m[4], 1.0)),
			Vector3(m[0], m[1], m[2])))
	var material := ShaderMaterial.new()
	material.shader = MIST_SHADER
	material.set_shader_parameter("image", MIST_IMAGE)
	material.set_shader_parameter("couleur", Color(str(spec.couleur)))
	material.set_shader_parameter("opacite", float(spec.opacite))
	material.set_shader_parameter("derive",
		0.0 if Settings.values.switch("mouvements_reduits") else 1.0)
	var mist := MultiMeshInstance3D.new()
	mist.name = "Brumes"
	mist.multimesh = multi
	mist.material_override = material
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist.add_to_group(TrailDressing.DENSE_GROUP)
	return mist


static func _fireflies(spec: Dictionary) -> CPUParticles3D:
	var color := Color(str(spec.get("couleur", "b8e060")))
	var swarm := LightShafts._dust(Vector3(spec.taille[0], spec.taille[1], spec.taille[2]) / 2.0,
		int(spec.nombre), color)
	swarm.name = "Lucioles"
	swarm.position = Vector3(spec.centre[0], spec.centre[1], spec.centre[2])
	swarm.lifetime = 5.0
	swarm.initial_velocity_max = 0.25
	(swarm.mesh as QuadMesh).size = Vector2.ONE * float(spec.get("grain", 0.12))
	swarm.add_to_group(TrailDressing.DENSE_GROUP)
	return swarm
