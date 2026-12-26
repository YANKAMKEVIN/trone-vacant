class_name FarLandmarks
extends Node3D
## Les pièces du lointain qu'on reconnaît ([FarScenery]) : le repère de la région, visible de
## partout (« pic_fumee » : un pic, sa fumée le jour, sa lueur le soir et la nuit), et les
## bâtiments vus de loin (l'École sur son éperon, fenêtres allumées le soir), cachés dans le lieu
## qui les contient. Formes du moteur, sans collision ni ombre, voilées comme les anneaux.

## Facettes du pic et de son éperon [D].
const PEAK_SIDES: int = 7
const SPUR_SUN := Vector3(-0.6, 0.3, 0.74)
const SPUR_SIDES: int = 14
## Fumée : grains, durée de vie (s) [D].
const SMOKE_PUFFS: int = 18
const SMOKE_LIFE: float = 16.0

var scenery: FarScenery


static func create(owner_scenery: FarScenery) -> FarLandmarks:
	var node := FarLandmarks.new()
	node.name = "Reperes"
	node.scenery = owner_scenery
	node._build()
	return node


func _build() -> void:
	var mark := FarLayout.landmark(scenery.far)
	if not mark.is_empty() and String(mark.get("nature", "")) == "pic_fumee":
		_build_peak(mark)
	for group in FarLayout.distant_buildings(scenery.far):
		_build_buildings(group)


## Le pic du repère : un cône à facettes qui plonge dans la mer de nuages, une calotte claire,
## la fumée qui monte du sommet, la lueur du feu aux moments dits.
func _build_peak(mark: Dictionary) -> void:
	var at: Vector2 = mark.local
	var distance := float(mark.distance)
	var foot := FarLayout.cloud_sea_y(scenery.far) - FarScenery.FOOT_BELOW_SEA
	var top := float(mark.sommet_y)
	var radius := float(mark.get("rayon", 100.0))
	var rock := scenery.shade(Color(String(mark.get("couleur", "#4a525c"))), distance)
	var summit := Vector3(at.x, top, at.y)
	# « forme » : « fumee » : la montagne est déjà dans la peinture ; seule sa fumée (et sa lueur) vit devant.
	if String(mark.get("forme", "")) == "fumee":
		_mark_life(mark, summit, distance)
		return
	# « forme » : « massif » : une montagne modelée au lieu du cône ([MountainMesh]).
	if String(mark.get("forme", "")) == "massif":
		add_child(scenery.mountains("Pic", [{"pied": Vector3(at.x, foot, at.y), "hauteur": top - foot,
			"rayon": radius * float(mark.get("evasement", 1.9)), "graine": 5, "neige": float(mark.get("ligne_neige", 0.62)),
			"brume": float(mark.get("brume", 0.5)), "voile": float(mark.get("voile", FarLayout.veil(scenery.far.region, distance))),
			"roche": Color(String(mark.get("couleur", "#4a525c"))), "dessus": Color(String(mark.get("neige", "#e4e9f0")))}], 150.0))
		_mark_life(mark, summit, distance)
		return
	var peak := _cone("Pic", radius, radius * 0.05, top - foot, PEAK_SIDES, rock)
	peak.position = Vector3(at.x, (top + foot) * 0.5, at.y)
	var cap_h := (top - foot) * 0.14
	var snow := scenery.shade(Color(String(mark.get("neige", "#e4e9f0"))), distance)
	var cap := _cone("Calotte", radius * 0.19, radius * 0.045, cap_h, PEAK_SIDES, snow)
	cap.position = Vector3(at.x, top - cap_h * 0.5 + 0.5, at.y)
	_mark_life(mark, summit, distance)


## Ce qui vit sur le repère : la fumée du sommet, la lueur du feu aux moments dits.
func _mark_life(mark: Dictionary, summit: Vector3, distance: float) -> void:
	var smoke: Dictionary = mark.get("fumee", {})
	if not smoke.is_empty():
		add_child(_smoke(summit, smoke, distance))
	var glow: Dictionary = mark.get("lueur", {})
	if scenery.moment in glow.get("moments", []):
		add_child(_glow("Lueur", summit + Vector3(0, 4, 0), Color(String(glow.couleur)),
			float(glow.get("taille", 20.0))))




## Bâtiments d'un groupe, bâtis comme le décor courant ([KitBuildings], textures du lieu
## « surfaces_de ») sans collision ni ombre portée, posés sur un éperon de roche qui plonge dans
## la mer de nuages ; éclairés par le soleil et voilés par le brouillard du moteur, comme le
## lieu. Fenêtres allumées aux moments dits.
func _build_buildings(group: Dictionary) -> void:
	var first := get_child_count()
	var at: Vector2 = group.local
	var ground := float(group.sol_y)
	var cap := float(scenery.far.cap)
	var source := RoomLayout.load_place(String(group.get("surfaces_de", "")))
	var materials := KitBuildings.materials_for(source.data.get("surfaces", {}))
	# « voile » (0 à 1, par moment) : à la place du brouillard du moteur, qui effacerait le groupe, une part de
	# brume fixée par les données ; « teinte » règle ses matières,
	# « teintes » {matière: couleur} l'une d'elles.
	var veil := float((group.get("voile", {}) as Dictionary).get(scenery.moment, -1.0))
	var own: Dictionary = group.get("teintes", {})
	for key: String in materials:
		var material: StandardMaterial3D = materials[key]
		material.albedo_color *= Color(str(own.get(key, group.get("teinte", "ffffff"))))
		if veil >= 0.0:
			material.albedo_color = material.albedo_color * Color(1.0 - veil, 1.0 - veil, 1.0 - veil)
			material.disable_fog = true
			material.emission_enabled = true
			material.emission = scenery.haze * Color(veil, veil, veil)
	var foot := FarLayout.cloud_sea_y(scenery.far) - FarScenery.FOOT_BELOW_SEA
	var spur_spec: Dictionary = group.get("eperon", {})
	var rock := scenery.shade(Color(String(spur_spec.get("couleur", "#3b4148"))), at.length())
	var lip := scenery.shade(Color(String(spur_spec.get("couleur_haut", "#7f968c"))), at.length())
	if String(spur_spec.get("forme", "")) == "massif":
		_crag(group, spur_spec, Vector3(at.x, ground, at.y), minf(ground - foot, float(spur_spec.get("profondeur", INF))))
	else:
		var spur := _mesh("Eperon_" + String(group.id), _spur_mesh(float(spur_spec.get("rayon_bas", 40.0)),
		float(spur_spec.get("rayon_haut", 26.0)), minf(ground - foot, float(spur_spec.get("profondeur", INF))), rock, lip, String(group.id).hash()), Color.WHITE)
		(spur.material_override as StandardMaterial3D).vertex_color_use_as_albedo = true
		(spur.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		spur.position = Vector3(at.x, ground - 0.05, at.y)
	# « torches » : [[x, y, z, taille], …] autour du groupe, allumées aux moments des fenêtres.
	for torch: Array in group.get("torches", []):
		if scenery.moment in (group.get("fenetres", {}) as Dictionary).get("moments", []):
			var flame := Vector2(float(torch[0]), float(torch[2])).rotated(-cap)
			add_child(_glow("Torche", Vector3(at.x + flame.x, ground + float(torch[1]), at.y + flame.y),
				Color("ff9a48"), float(torch[3])))
	var windows: Dictionary = group.get("fenetres", {})
	var lit: bool = scenery.moment in windows.get("moments", [])
	# « foyer » : {at [x, y, z], couleur, energie, portee} : les torches éclairent les façades, sans ombre.
	if lit and group.has("foyer"):
		var fire: Dictionary = group.foyer
		var lamp := OmniLight3D.new()
		lamp.name = "Foyer"
		lamp.light_color = Color(String(fire.couleur))
		lamp.light_energy = float(fire.energie)
		lamp.omni_range = float(fire.portee)
		var beside := Vector2(float(fire.at[0]), float(fire.at[2])).rotated(-cap)
		lamp.position = Vector3(at.x + beside.x, ground + float(fire.at[1]), at.y + beside.y)
		add_child(lamp)
	for spec: Dictionary in group.get("batisses", []):
		var placed := spec.duplicate(true)
		var offset := Vector2(float(spec.position[0]), float(spec.position[2])).rotated(-cap)
		placed["position"] = [at.x + offset.x, ground + float(spec.position[1]), at.y + offset.y]
		placed["yaw_deg"] = float(spec.get("yaw_deg", 0.0)) - rad_to_deg(cap)
		var body := KitBuildings.place(placed, materials)
		if body == null:
			continue
		body.name = "%s_%s" % [group.id, body.name]
		body.collision_layer = 0
		body.collision_mask = 0
		for child in body.find_children("*", "CollisionShape3D", true, false):
			child.queue_free()
		for mesh in body.find_children("*", "GeometryInstance3D", true, false):
			(mesh as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(body)
		if lit and String(spec.get("type", "")) == "maison":
			var size: Array = spec.get("taille", [3, 3, 3])
			# « halo » : taille de la lueur ; « facade » : posée devant le mur sud, pas au milieu du toit.
			var front := Vector2(0, float(size[1]) * 0.5 + 0.4).rotated(-cap) if bool(windows.get("facade", false)) else Vector2.ZERO
			add_child(_glow("Fenetre_" + body.name, body.position + Vector3(front.x,
				float(size[2]) * (0.4 if bool(windows.get("facade", false)) else 0.5), front.y),
				Color(String(windows.couleur)), float(windows.get("halo", 2.4))))
	_fade_near(first, float(group.get("visible_des", 0.0)))


## Un groupe vu de loin s'efface à moins de [param near] mètres de la caméra : de près, le lieu montre le sien.
func _fade_near(first: int, near: float) -> void:
	if near <= 0.0:
		return
	for i in range(first, get_child_count()):
		var nodes: Array[Node] = get_child(i).find_children("*", "GeometryInstance3D", true, false)
		nodes.append(get_child(i))
		for node in nodes:
			if node is GeometryInstance3D and not String(node.name).begins_with("Eperon"):
				(node as GeometryInstance3D).visibility_range_begin = near
				(node as GeometryInstance3D).visibility_range_begin_margin = 4.0


## Éperon modelé ([MountainMesh], « forme » : « massif ») : plateau d'herbe, parois à arêtes, pied dans la brume.
func _crag(group: Dictionary, spec: Dictionary, top: Vector3, depth: float) -> void:
	var wide := float(spec.get("rayon_bas", 60.0))
	add_child(scenery.mountains("Eperon_" + String(group.id), [{"pied": top - Vector3(0, depth + 0.3, 0),
		"hauteur": depth, "rayon": wide, "plateau": float(spec.get("rayon_haut", 26.0)) / wide,
		"graine": String(group.id).hash() % 1000, "neige": 0.8, "brume": float(spec.get("brume", 0.75)),
		"voile": float(spec.get("voile", FarLayout.veil(scenery.far.region, Vector2(top.x, top.z).length()))),
		"roche": Color(String(spec.get("couleur", "#3b4148"))), "dessus": Color(String(spec.get("couleur_haut", "#556b5e")))}], 60.0))


## Éperon de roche sous un groupe lointain : plateau d'herbe ([param lip]), épaule, flancs
## irréguliers éclairés d'un côté ([param rock]), pied fondu dans la brume. Origine au sommet.
func _spur_mesh(bottom: float, top: float, height: float, rock: Color, lip: Color, seed: int) -> ArrayMesh:
	var profile: Array = [[0.0, top * 0.92], [0.04, top * 1.08], [0.22, lerpf(top, bottom, 0.38)], [0.6, lerpf(top, bottom, 0.8)], [1.0, bottom]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for level in profile.size():
		var ring: Array[Vector3] = []
		for i in SPUR_SIDES:
			var angle := TAU * i / SPUR_SIDES
			var jitter := 1.0 if level == 0 else 0.82 + 0.36 * _noise(seed + level * 131 + i)
			var r := float(profile[level][1]) * jitter
			ring.append(Vector3(cos(angle) * r, -float(profile[level][0]) * height, sin(angle) * r))
		rings.append(ring)
	for i in SPUR_SIDES:
		st.set_color(lip)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(rings[0][(i + 1) % SPUR_SIDES])
		st.add_vertex(rings[0][i])
	for level in profile.size() - 1:
		for i in SPUR_SIDES:
			var j := (i + 1) % SPUR_SIDES
			var quad: Array[Vector3] = [rings[level][i], rings[level][j], rings[level + 1][j], rings[level + 1][i]]
			var normal := ((quad[1] - quad[0]).cross(quad[3] - quad[0])).normalized()
			if normal.dot(Vector3(quad[0].x, 0.0, quad[0].z)) < 0.0:
				normal = -normal
			var light := 0.72 + 0.28 * clampf(normal.dot(SPUR_SUN), -1.0, 1.0)
			var upper := (lip if level == 0 else rock) * Color(light, light, light)
			var lower := (rock * Color(light, light, light)).lerp(scenery.haze, float(profile[level + 1][0]) * 0.85)
			upper = upper.lerp(scenery.haze, float(profile[level][0]) * 0.85)
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_color(upper if k < 2 else lower)
				st.add_vertex(quad[k])
	return st.commit()


static func _noise(n: int) -> float:
	return float(hash(n) % 1000) / 1000.0


func _cone(id: String, bottom: float, top: float, height: float, sides: int, color: Color) -> MeshInstance3D:
	var cone := CylinderMesh.new()
	cone.bottom_radius = bottom
	cone.top_radius = top
	cone.height = maxf(height, 0.1)
	cone.radial_segments = sides
	cone.rings = 0
	return _mesh(id, cone, color)


func _mesh(id: String, mesh: Mesh, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.disable_fog = true
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Colonne de fumée lente, déjà pleine au chargement ; claire le jour, sombre la nuit.
func _smoke(summit: Vector3, spec: Dictionary, distance: float) -> CPUParticles3D:
	var night := scenery.moment in ["soir", "nuit"]
	var color := Color(String(spec.get("couleur_nuit" if night else "couleur_jour", "#c0c4cc")))
	color = color.lerp(scenery.haze, FarLayout.veil(scenery.far.region, distance) * 0.5)
	var width := float(spec.get("largeur", 20.0))
	var rise := float(spec.get("hauteur", 120.0))
	var puffs := CPUParticles3D.new()
	puffs.name = "Fumee"
	puffs.position = summit
	puffs.amount = SMOKE_PUFFS
	puffs.lifetime = SMOKE_LIFE
	puffs.preprocess = SMOKE_LIFE
	puffs.direction = Vector3(0.25, 1, 0)
	puffs.spread = 8.0
	puffs.gravity = Vector3.ZERO
	puffs.initial_velocity_min = rise / SMOKE_LIFE * 0.8
	puffs.initial_velocity_max = rise / SMOKE_LIFE * 1.2
	puffs.scale_amount_min = 0.6
	puffs.scale_amount_max = 1.0
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.35))
	grow.add_point(Vector2(1, 1.6))
	puffs.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, Color(color, 0.0))
	fade.set_color(1, Color(color, 0.0))
	fade.add_point(0.15, Color(color, 0.75))
	fade.add_point(0.6, Color(color, 0.45))
	puffs.color_ramp = fade
	var quad := QuadMesh.new()
	quad.size = Vector2(width, width)
	quad.material = _soft_material(false)
	puffs.mesh = quad
	puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return puffs


## Halo lumineux toujours tourné vers la caméra (feu, fenêtre), additif.
func _glow(id: String, at: Vector3, color: Color, size: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var material := _soft_material(true)
	material.albedo_color = color
	quad.material = material
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = quad
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## Tache ronde et douce, tournée vers la caméra, sans lumière ni brouillard.
static func _soft_material(additive: bool) -> StandardMaterial3D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.width = 64
	texture.height = 64
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	material.albedo_texture = texture
	material.vertex_color_use_as_albedo = not additive
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES if not additive else BaseMaterial3D.BILLBOARD_ENABLED
	material.disable_fog = true
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return material
