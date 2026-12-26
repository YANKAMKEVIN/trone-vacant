class_name GroundPatches
extends RefCounted
## Zones de sol d'un lieu (section `zones` de `data/lieux/<id>.json`) : tapis, parterres
## d'herbe, sentier, bassin. Chacune est une dalle peinte posée sur le sol, habillée d'une
## texture de « surfaces » ([SurfaceMaterial]).
##
## Champs : `id`, `surface` (clé de « surfaces »), `centre` [x, z], `taille` [largeur,
## profondeur], `hauteur` (épaisseur, 2 cm par défaut), `y` (hauteur du dessus si la dalle est
## posée sur une autre), `solide` (collision : un bassin qu'on ne traverse pas), `couleur`
## (teinte si la texture manque), `metal` (reflet métallique, pour l'eau). Une zone `decal`
## (chemin d'une image à transparence : natte, cercle gravé) pose l'image entière à plat, sans
## répétition ni collision, tournée de `yaw_deg`. `fondu` (m) : le bord s'efface dans le sol, d'un tracé
## irrégulier, au lieu de finir en dalle nette ; `meandre` (m) y ajoute de larges avancées et reculs.

## Épaisseur d'une zone sans « hauteur » [D] : juste au-dessus du sol, sans z-fighting.
const DEFAULT_HEIGHT: float = 0.02


## Ajoute les zones sous [param parent] (nœud « Zones ») ; rend ce nœud.
static func build(zones: Array, surfaces: Dictionary, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Zones"
	parent.add_child(root)
	for zone: Dictionary in zones:
		var node := place(zone, surfaces)
		root.add_child(node)
		if zone.has("fondu"):
			# La dalle reste à son nom, cachée : la lumière cuite du lieu la retrouve par son chemin.
			node.visible = false
			root.add_child(faded(zone, surfaces))
	return root


## Une zone : une dalle de la taille voulue, son dessus à `y` (son épaisseur sinon).
static func place(zone: Dictionary, surfaces: Dictionary) -> Node3D:
	if zone.has("decal"):
		return decal(zone)
	var size: Array = zone.get("taille", [1.0, 1.0])
	var at: Array = zone.get("centre", [0.0, 0.0])
	var height := float(zone.get("hauteur", DEFAULT_HEIGHT))
	var top := float(zone.get("y", height))
	var box := Vector3(size[0], height, size[1])
	var spec: Dictionary = surfaces.get(str(zone.get("surface", "")), {})
	var material := SurfaceMaterial.build(spec, str(zone.get("couleur", "3a3633")),
		float(zone.get("metal", 0.0)))
	var mesh := BoxMesh.new()
	mesh.size = box
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var position := Vector3(at[0], top - height / 2.0, at[1])
	if not bool(zone.get("solide", false)):
		instance.name = str(zone.get("id", "zone"))
		instance.position = position
		return instance
	var body := StaticBody3D.new()
	body.name = str(zone.get("id", "zone"))
	body.position = position
	body.add_child(instance)
	var shape := BoxShape3D.new()
	# Un bassin bas se franchirait d'un pas : la collision monte à hauteur de hanche.
	shape.size = Vector3(box.x, maxf(box.y, 1.0), box.z)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = shape.size.y / 2.0 - height / 2.0
	body.add_child(collider)
	return body


## Nappe au bord fondu, à la matière d'un chemin ([SoftPath]) : grille fine dont l'opacité tombe vers le bord.
static func faded(zone: Dictionary, surfaces: Dictionary) -> MeshInstance3D:
	var fade := float(zone.fondu)
	var drift := float(zone.get("meandre", 0.0))
	var half := Vector2(zone.taille[0], zone.taille[1]) / 2.0
	var plane := PlaneMesh.new()
	plane.size = half * 2.0
	plane.subdivide_width = clampi(int(half.x * 2.0 / 0.35), 4, 80)
	plane.subdivide_depth = clampi(int(half.y * 2.0 / 0.35), 4, 80)
	var arrays := plane.get_mesh_arrays()
	var noise := FastNoiseLite.new()
	noise.seed = hash(str(zone.get("id", "")))
	noise.frequency = 0.35
	var tones := PackedColorArray()
	for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		# Coins arrondis : distance au rectangle rentré de `fondu`, puis un méandre.
		var past := (Vector2(absf(p.x), absf(p.z)) - (half - Vector2.ONE * fade).max(Vector2.ZERO)).max(Vector2.ZERO).length()
		past += drift * noise.get_noise_2d(p.x * 1.7 + 40.0, p.z * 0.6)
		var rim := maxf(half.x - absf(p.x), 0.0) * maxf(half.y - absf(p.z), 0.0)
		var alpha := clampf(1.0 - past / fade + 0.75 * noise.get_noise_2d(p.x, p.z), 0.0, 1.0)
		tones.append(Color(1, 1, 1, alpha if rim > 0.001 else 0.0))
	arrays[Mesh.ARRAY_COLOR] = tones
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var instance := MeshInstance3D.new()
	instance.name = str(zone.get("id", "zone")) + "_fondue"
	instance.mesh = mesh
	instance.material_override = SoftPath.material(surfaces.get(str(zone.surface), {}))
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = Vector3(zone.centre[0], float(zone.get("y", DEFAULT_HEIGHT)), zone.centre[1])
	return instance


## Image posée à plat (son fond transparent découpé), juste au-dessus du sol.
static func decal(zone: Dictionary) -> MeshInstance3D:
	var size: Array = zone.get("taille", [1.0, 1.0])
	var at: Array = zone.get("centre", [0.0, 0.0])
	var plane := PlaneMesh.new()
	plane.size = Vector2(size[0], size[1])
	var material := StandardMaterial3D.new()
	var path := str(zone.decal)
	if ResourceLoader.exists(path):
		material.albedo_texture = load(path) as Texture2D
	else:
		push_error("Zone sans image : %s" % zone.get("id", "?"))
		material.albedo_color = Color(str(zone.get("couleur", "3a3633")))
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = 0.5
	material.roughness = float(zone.get("rugosite", 0.9))
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var instance := MeshInstance3D.new()
	instance.name = str(zone.get("id", "decal"))
	instance.mesh = plane
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = Vector3(at[0], float(zone.get("y", DEFAULT_HEIGHT + 0.005)), at[1])
	instance.rotation.y = deg_to_rad(float(zone.get("yaw_deg", 0.0)))
	return instance
