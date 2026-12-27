class_name ArmamentMesh
extends RefCounted
## Armes originales d'Ekondo : courbes, arêtes et ligatures, regroupées par matière.

const PATH := "res://data/personnages/armes_combat.json"
static var _data: Dictionary = {}
static var _meshes: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func mesh_for(id: String) -> ArrayMesh:
	if _meshes.has(id):
		return _meshes[id]
	var spec: Dictionary = data().armes.get(id, {})
	if spec.is_empty():
		return null
	var g := ArmamentGeometry.new()
	var length := float(spec.longueur)
	var radius := float(spec.rayon)
	var kind := String(spec.forme)
	match kind:
		"lame":
			g.blade(float(spec.lame), float(spec.largeur), float(spec.courbe), 0.13)
			g.grip(-0.06, 0.18, radius)
			g.tube([Vector3(-0.1, 0.12, 0), Vector3(0, 0.14, 0),
				Vector3(0.1, 0.12, 0)] as Array[Vector3],
				[0.012, 0.018, 0.012] as Array[float], "laiton")
			g.band(-0.07, radius * 1.4)
		"sabre":
			g.sabre_blade(float(spec.lame), float(spec.largeur), float(spec.courbe), 0.135)
			g.grip(-0.06, 0.18, radius, "bronze")
			# Garde en S, bouts renflés, et pommeau rond.
			g.tube([Vector3(-0.075, 0.098, 0), Vector3(-0.07, 0.106, 0), Vector3(-0.045, 0.122, 0),
				Vector3(0, 0.13, 0), Vector3(0.045, 0.138, 0), Vector3(0.07, 0.154, 0),
				Vector3(0.075, 0.162, 0)] as Array[Vector3],
				[0.004, 0.011, 0.007, 0.015, 0.007, 0.011, 0.004] as Array[float], "bronze", 14)
			g.tube([Vector3(0, -0.092, 0), Vector3(0, -0.084, 0), Vector3(0, -0.072, 0),
				Vector3(0, -0.058, 0)] as Array[Vector3],
				[0.006, radius * 1.25, radius * 1.4, radius] as Array[float], "bronze", 14)
		"arc", "arbalete":
			_bow(g, length, radius, kind == "arbalete")
		"fronde":
			var points: Array[Vector3] = []
			var radii: Array[float] = []
			for i in 25:
				var t := float(i) / 24
				points.append(Vector3(sin(PI * t) * length * 0.25,
					sin(PI * t) * length, cos(PI * t) * length * 0.08))
				radii.append(radius * (3.0 if i in [11, 12, 13] else 1.0))
			g.tube(points, radii, "cuir", 6)
			g.grip(-0.03, 0.06, radius * 1.7)
		"bouclier":
			g.shield(length)
		_:
			var end := length * 0.65
			g.tube([Vector3(0, -length * 0.35, 0), Vector3(0, end, 0)] as Array[Vector3],
				[radius * 1.1, radius] as Array[float], "bois", 12)
			g.grip(-0.08, 0.18, radius * 1.08)
			g.band(-length * 0.32, radius * 1.2)
			g.band(end - 0.05, radius * 1.3, 0.045)
			match kind:
				"lance", "harpon":
					g.blade(float(spec.lame), float(spec.largeur), 0, end)
					if kind == "harpon":
						for side in [-1, 1]:
							g.tube([Vector3(0, end + 0.12, 0),
								Vector3(side * 0.075, end + 0.03, 0)] as Array[Vector3],
								[0.014, 0.002] as Array[float], "acier", 6)
				"masse":
					var r := float(spec.tete)
					# Fer forgé sombre, collier et bagues de laiton : une masse qui pèse [D].
					g.tube([Vector3(0, end - r * 1.15, 0), Vector3(0, end - r * 0.4, 0),
						Vector3(0, end + r * 0.15, 0), Vector3(0, end + r, 0)] as Array[Vector3],
						[r * 0.45, r * 0.95, r * 1.0, r * 0.6] as Array[float], "fer_noir", 10)
					g.band(end - r * 0.55, r * 1.0, 0.03)
					g.band(end + r * 0.55, r * 0.85, 0.03)
					g.band(end - r * 1.05, r * 0.55, 0.04)
				"marteau":
					var r := float(spec.tete)
					g.tube([Vector3(-r * 1.7, end, 0), Vector3(r * 1.7, end, 0)] \
						as Array[Vector3], [r, r] as Array[float], "acier", 6)
				"pagaie":
					g.blade(float(spec.lame), float(spec.largeur), 0, end, "bois")
				"torche":
					g.tube([Vector3(0, end - 0.04, 0), Vector3(0, end + 0.05, 0),
						Vector3(0.025, end + 0.22, 0)] as Array[Vector3],
						[radius * 2, radius * 1.6, 0.001] as Array[float], "braise", 7)
				"baton":
					if bool(spec.get("joyau", false)):
						g.tube([Vector3(0, end, 0), Vector3(0, end + 0.07, 0),
							Vector3(0, end + 0.16, 0)] as Array[Vector3],
							[0.015, 0.055, 0.002] as Array[float], "joyau", 6)
	var materials := {}
	for key: String in data().palette:
		var raw: Array = data().palette[key]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(String(raw[0]))
		mat.metallic = float(raw[1])
		mat.roughness = float(raw[2])
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.vertex_color_use_as_albedo = key == "acier_sabre"
		if key in ["joyau", "braise"]:
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = 0.5
		materials[key] = mat
	var mesh := g.finish(materials)
	_meshes[id] = mesh
	return mesh


static func _bow(g: ArmamentGeometry, length: float, radius: float, crossbow: bool) -> void:
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	for i in 17:
		var t := float(i) / 16 * 2 - 1
		var p := Vector3(0, t * length * 0.5, -(1 - t * t) * length * 0.17)
		if crossbow:
			p = Vector3(p.y, 0.25, p.z)
		points.append(p)
		radii.append(radius * (1.0 - absf(t) * 0.65))
	g.tube(points, radii, "bois", 8)
	if crossbow:
		g.tube([points[0], points[-1]] as Array[Vector3],
			[0.002, 0.002] as Array[float], "corde", 4)
	g.grip(-0.08, 0.16, radius * 1.25)
	if crossbow:
		g.tube([Vector3(0, -0.15, 0), Vector3(0, 0.43, 0)] as Array[Vector3],
			[0.04, 0.03] as Array[float], "bois", 6)


static func arrow() -> ArrayMesh:
	if _meshes.has("_fleche"):
		return _meshes["_fleche"]
	var spec: Dictionary = data().fleche
	var g := ArmamentGeometry.new()
	var length := float(spec.longueur)
	g.tube([Vector3.ZERO, Vector3(0, length, 0)] as Array[Vector3],
		[float(spec.rayon), float(spec.rayon)] as Array[float], "bois", 6)
	g.blade(float(spec.lame), float(spec.largeur), 0, length)
	var materials := {}
	for key in ["bois", "acier"]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(String(data().palette[key][0]))
		mat.metallic = float(data().palette[key][1])
		mat.roughness = float(data().palette[key][2])
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		materials[key] = mat
	var mesh := g.finish(materials)
	_meshes["_fleche"] = mesh
	return mesh
