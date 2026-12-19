class_name FxParticles
extends RefCounted
## Gerbes de particules des effets de combat ([BattleFx]) : particules CPU (aucun shader de
## process à compiler sur le téléphone), dessinées par un seul matériau additif en billboard.

## Gerbes : nombre, vie (s), vitesse min/max, gravité (+ = monte), taille, ouverture (°),
## forme d'émission (point, sphere, disque, anneau), rayon, explosivité ; `feu` : rampe de feu.
const BURSTS: Dictionary = {
	"contact_lance": {"n": 8, "vie": 0.16, "v": [0.35, 0.9], "g": -0.8, "taille": 0.035, "ouv": 110.0, "forme": "sphere", "r": 0.025, "expl": 1.0},
	"eclat": {"n": 26, "vie": 0.4, "v": [3.0, 7.0], "g": -9.0, "taille": 0.12, "ouv": 180.0, "forme": "sphere", "r": 0.05, "expl": 1.0},
	"eclat_lourd": {"n": 44, "vie": 0.55, "v": [4.0, 9.5], "g": -10.0, "taille": 0.17, "ouv": 180.0, "forme": "sphere", "r": 0.1, "expl": 1.0},
	"etincelles": {"n": 28, "vie": 0.5, "v": [1.0, 3.0], "g": 0.0, "taille": 0.09, "ouv": 180.0, "forme": "sphere", "r": 0.4, "expl": 0.3},
	"motes": {"n": 28, "vie": 1.0, "v": [0.5, 1.4], "g": 1.4, "taille": 0.13, "ouv": 25.0, "forme": "disque", "r": 0.5, "expl": 0.1},
	"flammes": {"n": 38, "vie": 0.65, "v": [1.0, 2.6], "g": 3.0, "taille": 0.34, "ouv": 25.0, "forme": "disque", "r": 0.35, "expl": 0.4, "feu": true},
	"flammes_main": {"n": 20, "vie": 0.5, "v": [0.3, 0.8], "g": 2.0, "taille": 0.22, "ouv": 30.0, "forme": "sphere", "r": 0.12, "expl": 0.0, "feu": true},
	"eclaboussure": {"n": 32, "vie": 0.55, "v": [2.0, 4.2], "g": -9.0, "taille": 0.13, "ouv": 60.0, "forme": "disque", "r": 0.2, "expl": 1.0},
	"poussiere": {"n": 18, "vie": 0.7, "v": [0.6, 1.6], "g": 0.3, "taille": 0.36, "ouv": 80.0, "forme": "disque", "r": 0.4, "expl": 0.9, "terne": true},
	"aura": {"n": 30, "vie": 0.8, "v": [0.5, 1.4], "g": 1.6, "taille": 0.14, "ouv": 10.0, "forme": "anneau", "r": 0.45, "expl": 0.0},
	"brume": {"n": 14, "vie": 1.1, "v": [0.2, 0.6], "g": 0.2, "taille": 0.7, "ouv": 180.0, "forme": "sphere", "r": 0.6, "expl": 0.6, "terne": true},
}

static var _particle_mat: StandardMaterial3D
static var _ramps: Dictionary = {}


## Gerbe [param kind] de [param color] ; [param share] : part des particules (niveau de
## graphismes) ; à placer puis à lancer (`emitting`).
static func make(kind: String, color: Color, share: float, speed: float, continuous: bool = false) -> CPUParticles3D:
	var b: Dictionary = BURSTS[kind]
	var p := CPUParticles3D.new()
	p.amount = maxi(3, roundi(float(b.n) * share))
	p.lifetime = float(b.vie)
	p.one_shot = not continuous
	p.explosiveness = 0.0 if continuous else float(b.expl)
	p.speed_scale = speed
	p.local_coords = false
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * float(b.taille)
	var painted := FxPainted.particle_material(kind)
	quad.material = painted if painted != null else particles_material()
	p.mesh = quad
	if painted != null:
		quad.size *= FxPainted.scale(kind)
	if painted != null and FxPainted.spins(kind):
		p.angle_min = -180.0
		p.angle_max = 180.0
	p.direction = Vector3.UP
	p.spread = float(b.ouv)
	p.initial_velocity_min = float(b.v[0])
	p.initial_velocity_max = float(b.v[1])
	p.gravity = Vector3(0, float(b.g), 0)
	p.damping_min = 1.0
	p.damping_max = 2.5
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	p.scale_amount_curve = _shrink_curve()
	match String(b.forme):
		"sphere":
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = float(b.r)
		"disque", "anneau":
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			p.emission_ring_axis = Vector3.UP
			p.emission_ring_height = 0.05
			p.emission_ring_radius = float(b.r)
			p.emission_ring_inner_radius = float(b.r) * (0.85 if b.forme == "anneau" else 0.0)
	var tint := color
	if kind == "brume":
		tint = Color(color, 0.42)
	elif b.get("terne", false):
		tint = color.lerp(Color(0.62, 0.55, 0.47), 0.6)
		tint.a = 0.35
	p.color = Color.WHITE if b.get("feu", false) else tint
	p.color_ramp = ramp("feu" if b.get("feu", false) else "fondu")
	return p


static func particles_material() -> StandardMaterial3D:
	if _particle_mat == null:
		_particle_mat = additive(true)
		var tex := GradientTexture2D.new()
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.55))
		tex.gradient = g
		tex.width = 64
		tex.height = 64
		_particle_mat.albedo_texture = tex
	return _particle_mat


static func additive(billboard: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.disable_receive_shadows = true
	if billboard:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return mat


static func ramp(kind: String) -> Gradient:
	if not _ramps.has(kind):
		var g := Gradient.new()
		if kind == "feu":
			g.set_color(0, Color(1.0, 0.95, 0.75, 1.0))
			g.set_color(1, Color(0.55, 0.08, 0.03, 0.0))
			g.add_point(0.35, Color(1.0, 0.6, 0.18, 0.95))
		else:
			g.set_color(0, Color(1, 1, 1, 1))
			g.set_color(1, Color(1, 1, 1, 0))
			g.add_point(0.6, Color(1, 1, 1, 0.7))
		_ramps[kind] = g
	return _ramps[kind]


static func _shrink_curve() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(1, 0.2))
	return c
