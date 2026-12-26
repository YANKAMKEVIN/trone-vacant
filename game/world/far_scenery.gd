class_name FarScenery
extends Node3D
## Le lointain d'un lieu en plein air (voie C, lot C1) : anneaux de silhouettes (pins, contreforts,
## crêtes, sommets) sans collision ni ombre, mer de nuages sous le lieu, repère de la région et
## bâtiments vus de loin ([FarLandmarks]), panorama peint à 360° derrière tout. Points calculés
## par [FarLayout] ; couleurs tirées du moment ([SkyProfile]) : chaque silhouette est éclairée
## par la lumière du moment puis voilée vers la couleur du brouillard selon sa distance, et ses
## pieds se fondent dans la mer de nuages (brouillard de hauteur peint dans les sommets).
##
## Coût : quelques milliers de triangles opaques sans éclairage (un appel de dessin par anneau),
## aucun calcul par image hormis le suivi de la caméra par la mer et le panorama.

const PANORAMA_SHADER: Shader = preload("res://game/world/far_panorama.gdshader")
## Marge sous la mer de nuages où descendent les pieds des silhouettes.
const FOOT_BELOW_SEA: float = 6.0
## Distance de vue de la caméra quand le lieu a un lointain.
## Morceaux de la bande peinte, côte à côte d'ouest en est (chacun sous 2048 px).
const PANORAMA_PARTS: Array[String] = ["panorama", "panorama_2", "panorama_3"]
const CAMERA_FAR: float = 2400.0
## Anneaux et quartiers de la mer de nuages ; la nappe ondule doucement en clarté [D].
const SEA_RINGS: int = 14
const SEA_SECTORS: int = 48

var far: Dictionary = {}
var haze: Color = Color(0.7, 0.75, 0.8)
var light: Color = Color.WHITE
## Densité du brouillard du moment : la plaine se voile comme le lieu à son pied.
var haze_density: float = 0.004
var moment: String = "jour"
var rings: Array[MeshInstance3D] = []
var sea: MeshInstance3D
## Support du panorama : suit la caméra ; le cylindre y est décalé en hauteur.
var panorama: Node3D
var landmarks: FarLandmarks
## Plaine en relief ([FarPlain]) d'une région sans mer de nuages ; null sinon.
var plain: Node3D


## Lointain du lieu [param place_data] sous le ciel [param profile] ; null sans lointain.
static func create(place_data: Dictionary, profile: Dictionary) -> FarScenery:
	var layout := FarLayout.for_place(place_data)
	if layout.is_empty():
		return null
	var scenery := FarScenery.new()
	scenery.name = "Lointain"
	scenery.far = layout
	scenery.apply_profile(profile)
	scenery._build()
	return scenery


## Couleurs du moment : brume du brouillard, lumière = ambiance + soleil, réglées par la région.
func apply_profile(profile: Dictionary) -> void:
	var spec: Dictionary = far.region.get("lumiere", {})
	haze = profile.get("brouillard_couleur", haze)
	# `brumes` : le voile du lointain peut suivre la teinte du ciel peint plutôt que celle du brouillard.
	var veils: Dictionary = far.region.get("brumes", {})
	if veils.has(String(profile.get("moment", "jour"))):
		haze = Color(String(veils[String(profile.get("moment", "jour"))]))
	haze_density = float(profile.get("brouillard_densite", haze_density))
	moment = String(profile.get("moment", "jour"))
	var ambient: Color = profile.get("ambiance", Color.GRAY)
	var sun: Color = profile.get("soleil_couleur", Color.WHITE)
	var sun_energy := float(profile.get("soleil_energie", 1.0))
	light = ambient * float(spec.get("ambiance", 1.0)) + sun * sun_energy * float(spec.get("soleil", 0.3))
	# Réglage par moment de la région : de nuit, neiges et crêtes ne doivent pas luire.
	light *= float((spec.get("moments", {}) as Dictionary).get(moment, 1.0))
	light.a = 1.0


## Couleur [param base] éclairée par le moment puis voilée à [param distance].
func shade(base: Color, distance: float) -> Color:
	var lit := Color(base.r * light.r * 2.0, base.g * light.g * 2.0, base.b * light.b * 2.0)
	return lit.lerp(haze, FarLayout.veil(far.region, distance))


func _ready() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		camera.far = maxf(camera.far, CAMERA_FAR)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	if camera.far < CAMERA_FAR:
		camera.far = CAMERA_FAR
	var at := camera.global_position
	if sea != null and not (far.region.mer_nuages as Dictionary).has("bancs"):
		sea.global_position = Vector3(at.x, sea.global_position.y, at.z)
	if panorama != null:
		panorama.global_position = at


func _build() -> void:
	for ring: Dictionary in far.region.get("anneaux", []):
		# `absent` : le lieu met autre chose à la place de cet anneau (des pins modelés, des pics).
		rings.append(_add_mesh("Anneau_" + String(ring.id), null) if bool(ring.get("absent", false)) else _ring_mesh(ring))
	if far.region.has("pics"):
		add_child(_peaks(far.region.pics))
	# Une région de plaine montre son sol jusqu'à l'horizon à la place de la mer de nuages.
	plain = FarPlain.build(self)
	if plain == null:
		sea = _sea_mesh()
	panorama = _panorama_mesh()
	if bool(far.get("reperes", true)):
		landmarks = FarLandmarks.create(self)
		add_child(landmarks)


## Rideau d'un anneau : pour chaque échantillon, le haut (couleur de l'anneau voilée, neige
## au-dessus de la ligne), une ligne de brume à hauteur fixe au-dessus de la mer de nuages, et le
## pied dans la mer : le fondu vers la brume reste horizontal d'un bout à l'autre. Une forêt
## pose ses arbres (triangles effilés tournés vers le lieu) sur le haut du sous-bois.
func _ring_mesh(ring: Dictionary) -> MeshInstance3D:
	var points := FarLayout.ring_profile(far, ring)
	var distance := FarLayout.ring_radius(far, ring)
	var base := shade(Color(String(ring.get("couleur", "#404850"))), distance)
	var trees := FarLayout.forest_trees(far, ring)
	# Sous-bois d'une forêt : dans l'ombre des arbres, plus sombre qu'eux.
	var body := base.darkened(0.22) if not trees.is_empty() else base
	var snow := shade(Color(String(ring.get("neige", "#ffffff"))), distance)
	var snowy := ring.has("neige")
	var snow_line := float(ring.get("ligne_neige", 120.0)) - float(far.altitude)
	var sea_y := FarLayout.cloud_sea_y(far)
	var band := sea_y + float(far.region.get("pied_brume", 30.0))
	var foot := sea_y - FOOT_BELOW_SEA
	# `fondu` (ou un versant boisé) : l'anneau se perd dans la brume dès la crête, au lieu d'un aplat.
	var low := body.lerp(haze, float(ring.get("fondu", FarWoods.HAZE_SHARE if ring.has("boise") else 0.0)))
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var n := points.size()
	for i in n:
		var p := points[i]
		var q := points[(i + 1) % n]
		var cp := snow if snowy and p.y > snow_line else body
		var cq := snow if snowy and q.y > snow_line else body
		var bp := minf(band, p.y - 0.5)
		var bq := minf(band, q.y - 0.5)
		_quad(verts, colors, [p, q, Vector3(q.x, bq, q.z), Vector3(p.x, bp, p.z)], [cp, cq, low, low])
		_quad(verts, colors, [Vector3(p.x, bp, p.z), Vector3(q.x, bq, q.z), Vector3(q.x, foot, q.z),
			Vector3(p.x, foot, p.z)], [low, low, haze, haze])
	if ring.has("boise"):
		_woods(verts, colors, points, band, ring.boise, base)
	for i in trees.size():
		var tree := trees[i]
		var at := Vector3(tree.x, tree.y, tree.z)
		var side := Vector3(-at.z, 0.0, at.x).normalized() * tree.w * 0.21
		var tone := base.darkened(0.1 * FarLayout._hash(i, 41)).lightened(0.06 * FarLayout._hash(i, 43))
		var apex := Vector3(at.x, at.y + tree.w, at.z)
		# Deux pans : l'un dans la lumière, l'autre dans l'ombre, et le pin prend du volume.
		verts.append_array([at - side, apex, at, at, apex, at + side])
		var lit := tone.lightened(0.1)
		var dark := tone.darkened(0.18)
		colors.append_array([lit, lit, lit, dark, dark, dark])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return _add_mesh("Anneau_" + String(ring.get("id", "?")), mesh)


## Versant boisé ([FarWoods]) : chaque pin a un pan clair et un pan sombre, et son pied prend la teinte
## du versant à sa hauteur. Mêmes sommets sans lumière que l'anneau, même appel de dessin.
func _woods(verts: PackedVector3Array, colors: PackedColorArray, points: PackedVector3Array, band: float,
		spec: Dictionary, base: Color) -> void:
	var ranks := PackedFloat32Array()
	var trees := FarWoods.trees(points, band, spec, 57, ranks)
	for i in trees.size():
		var tree := trees[i]
		var at := Vector3(tree.x, tree.y, tree.z)
		var side := Vector3(-at.z, 0.0, at.x).normalized() * tree.w * 0.19
		var apex := at + Vector3.UP * tree.w
		var ground := base.lerp(haze, ranks[i] * FarWoods.HAZE_SHARE)
		var tip := ground.darkened(0.1 + 0.12 * FarLayout._hash(i, 41))
		verts.append_array([at - side, apex, at, at, apex, at + side])
		colors.append_array([ground, tip.lightened(0.07), ground, ground, tip, ground])


## Deux triangles a-b-c, a-c-d.
static func _quad(verts: PackedVector3Array, colors: PackedColorArray, at: Array, tone: Array) -> void:
	for k: int in [0, 1, 2, 0, 2, 3]:
		verts.append(at[k])
		colors.append(tone[k])


## Cimes qui percent la mer de nuages autour d'un lieu (`pics` : [{at [x, z] du lieu, hauteur (au-dessus de la mer),
## rayon, graine, neige}]) : un seul maillage ([MountainMesh]).
func _peaks(specs: Array) -> MeshInstance3D:
	var peaks: Array[Dictionary] = []
	var sea_y := FarLayout.cloud_sea_y(far)
	for spec: Dictionary in specs:
		var at := Vector2(spec.at[0], spec.at[1])
		peaks.append({"pied": Vector3(at.x, sea_y - 8.0, at.y), "hauteur": float(spec.hauteur) + 8.0,
			"rayon": float(spec.rayon), "graine": int(spec.graine), "neige": float(spec.get("neige", 0.55)),
			"brume": float(spec.get("brume", 0.45)), "voile": FarLayout.veil(far.region, at.length()),
			"roche": Color(str(spec.get("roche", "#4d545e"))), "dessus": Color(str(spec.get("dessus", "#e4e9f0")))})
	return mountains("Pics", peaks, 90.0)


## Montagnes modelées aux couleurs du moment, prêtes à poser dans le lointain.
func mountains(id: String, peaks: Array[Dictionary], grain_m: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = MountainMesh.build(peaks, light)
	node.material_override = MountainMesh.material(haze, grain_m)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## Mer de nuages : disque en grille polaire qui suit la caméra, plus clair par bancs, qui rejoint
## la couleur de la brume au bord.
func _sea_mesh() -> MeshInstance3D:
	var spec: Dictionary = far.region.get("mer_nuages", {})
	var radius := float(spec.get("rayon", 1200.0))
	if spec.has("bancs"):
		var banks := CloudSea.build(spec, radius, haze, light, moment)
		banks.position.y = FarLayout.cloud_sea_y(far)
		add_child(banks)
		return banks
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var bright := haze.lightened(0.12)
	var dark := haze.darkened(0.12)
	verts.append(Vector3.ZERO)
	colors.append(dark)
	for r in SEA_RINGS:
		var t := float(r + 1) / float(SEA_RINGS)
		var dist := radius * t * t
		for s in SEA_SECTORS:
			var angle := TAU * float(s) / float(SEA_SECTORS)
			verts.append(Vector3(sin(angle) * dist, 0.0, cos(angle) * dist))
			var puff := FarLayout._hash(r * 131 + s, 29)
			colors.append(dark.lerp(bright, puff).lerp(haze, t))
	for s in SEA_SECTORS:
		indices.append_array([0, 1 + s, 1 + (s + 1) % SEA_SECTORS])
	for r in SEA_RINGS - 1:
		var inner := 1 + r * SEA_SECTORS
		var outer := inner + SEA_SECTORS
		for s in SEA_SECTORS:
			var s2 := (s + 1) % SEA_SECTORS
			indices.append_array([inner + s, outer + s, outer + s2, inner + s, outer + s2, inner + s2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node := _add_mesh("MerDeNuages", mesh)
	node.position.y = FarLayout.cloud_sea_y(far)
	return node


## Panorama peint : bande à 360° autour de la caméra, teintée par le moment, fondue dans la brume
## en bas et dans le ciel en haut. Absent tant que la région n'a pas sa peinture.
func _panorama_mesh() -> Node3D:
	var spec: Dictionary = far.region.get("panorama", {})
	var paths: Array = spec.get("textures", [])
	if paths.is_empty() or paths.size() > PANORAMA_PARTS.size() or not paths.all(func(p: Variant) -> bool: return ResourceLoader.exists(String(p))):
		return null
	var radius := float(spec.get("rayon", 1800.0))
	var low := radius * tan(deg_to_rad(float(spec.get("elevation_bas", -10.0))))
	var high := radius * tan(deg_to_rad(float(spec.get("elevation_haut", 35.0))))
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = high - low
	cylinder.radial_segments = 64
	cylinder.rings = 1
	cylinder.cap_top = false
	cylinder.cap_bottom = false
	var material := ShaderMaterial.new()
	material.shader = PANORAMA_SHADER
	for i in paths.size():
		material.set_shader_parameter(PANORAMA_PARTS[i], load(String(paths[i])))
	material.set_shader_parameter("parts", paths.size())
	# « ciel » : [début, fin] (parts de la hauteur) du fondu vers le ciel peint, que la bande cachait la nuit.
	if spec.has("ciel"):
		material.set_shader_parameter("sky_band", float(spec.ciel[1]) - float(spec.ciel[0]))
		material.set_shader_parameter("sky_end", float(spec.ciel[1]))
	# « entier » : toute la hauteur de la peinture (sans lui, sa moitié haute seulement).
	material.set_shader_parameter("etendue", 2.0 if bool(spec.get("entier", false)) else 1.0)
	# « brume » : part de la hauteur noyée au pied des montagnes peintes.
	if spec.has("brume"):
		material.set_shader_parameter("haze_band", float(spec.brume))
	material.set_shader_parameter("tint", _panorama_tint(spec))
	material.set_shader_parameter("haze", haze)
	material.set_shader_parameter("offset", float(spec.get("decalage_deg", 0.0)) / 360.0)
	var holder := Node3D.new()
	holder.name = "Panorama"
	add_child(holder)
	var node := MeshInstance3D.new()
	node.name = "Bande"
	node.mesh = cylinder
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = radius
	holder.add_child(node)
	node.position.y = (high + low) * 0.5
	return holder


## Teinte du panorama : la lumière du moment, réglée par moment dans les données [D].
func _panorama_tint(spec: Dictionary) -> Color:
	var tints: Dictionary = spec.get("teintes", {})
	if tints.has(moment):
		return Color(String(tints[moment]))
	return Color(light.r * 1.6, light.g * 1.6, light.b * 1.6).clamp(Color(0, 0, 0), Color(1.2, 1.2, 1.2))


func _add_mesh(id: String, mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = mesh
	node.material_override = silhouette_material()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Matériau des silhouettes : couleur des sommets, sans lumière ni brouillard du moteur (le
## voile est déjà peint), visible des deux côtés.
static func silhouette_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	# Les couleurs calculées sont en sRGB, comme le ciel et le brouillard : lues en linéaire, les
	# lointains sortaient presque blancs, de jour comme de nuit.
	material.vertex_color_is_srgb = true
	material.disable_fog = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material
