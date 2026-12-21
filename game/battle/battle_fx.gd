class_name BattleFx
extends Node3D
## Effets visuels du combat (`mises_en_scene.json`, [BattleStaging]) : gerbes de particules,
## arcs de lame, anneaux, colonnes, dômes, sceaux, éclairs et projectiles. Tout est dans le repère
## du terrain ([BattleStage]) et s'efface seul.
##
## Perf mobile : matériaux additifs (particules en billboard, formes ; plus un par effet peint,
## [FxPainted]), préparés au début du combat ([method prewarm]) ; des particules CPU (pas de shader de
## process à compiler) en petit nombre, réduites par niveau de graphismes ; une lumière brève à
## l'impact, absente au niveau bas.

## Au-delà de 1 : la lueur (glow) des niveaux haut et moyen prend les effets [D].
const GLOW: float = 1.4
## Effets posés au sol plutôt qu'au buste.
const GROUND: Array[String] = ["onde", "onde_large", "poussiere", "runes", "dome", "colonne", "motes", "aura", "flammes"]

static var _shape_mat: StandardMaterial3D

## Vitesse des animations (Réglages ; les tests vont plus vite).
var speed: float = 1.0
## Mouvements réduits : lumières adoucies (accessibilité : pas d'éclair plein écran).
var reduced_motion: bool = false
## Charge du niveau de graphismes ({particules, lumieres, detail}).
var load: Dictionary = {"particules": 1.0, "lumieres": true, "detail": true}
var camera: Camera3D
var _rng := RandomNumberGenerator.new()
var _shapes := BattleFxShapes.new(self)

## Joue l'effet [param kind] au point [param at] (pieds du combattant) ; [param height] : sa
## taille ; [param toward] : d'où vient le coup (lanceur), pour orienter lames et traits.
func spawn(kind: String, at: Vector3, color: Color, height: float = 1.6,
		toward: Vector3 = Vector3.ZERO, strength: float = 1.0) -> void:
	var chest := at + Vector3.UP * height * 0.6
	FxResidue.spawn(self, kind, at, color)
	if FxMasseImpact.dispatch(self,kind,chest,toward,color): return
	if FxParticles.BURSTS.has(kind):
		var base := at if kind in GROUND else chest
		if kind == "flammes_main":
			base = at + Vector3.UP * height * 0.75
		_burst(kind, base, color)
		return
	match kind:
		"trainee":
			_shapes.slash(FxMeshes.arc(0.85, 0.22), chest, color, _rng.randf_range(-40, 40), 0.26)
		"griffes":
			for i in 3:
				_shapes.slash(FxMeshes.arc(0.6, 0.07, -60, 120), chest + Vector3(0, (i - 1) * 0.16, 0), color, -50.0, 0.22, 0.03 * i)
		"estoc":
			_shapes.thrust(chest, toward, color)
		"tourbillon":
			_shapes.whirl(chest, color)
		"onde", "onde_large":
			_shapes.wave(at, color, 1.6 if kind == "onde" else 3.6, 0.45 if kind == "onde" else 0.7)
		"colonne":
			_shapes.column(at, color)
		"dome":
			_shapes.dome(at, color, height)
		"runes":
			_shapes.seal(at, color)
		"revelation":
			_shapes.reveal(chest, color)
		"anneaux":
			_shapes.coils(at, color, height)
		"eclair_ciel":
			_bolt(at + Vector3(_rng.randf_range(-0.8, 0.8), 7.5, -0.5), chest, color)
			_shapes.wave(at, color, 1.2, 0.35)
	if kind in ["eclat_lourd", "eclair_ciel", "onde_large", "colonne", "dome"] or strength > 1.0:
		_light(chest, color, strength)


## Effet entre plusieurs points (chaîne du Lien, arc qui rebondit d'une cible à l'autre).
func link(kind: String, points: Array[Vector3], color: Color) -> void:
	for i in points.size() - 1:
		if kind == "chaine":
			_bolt(points[i], points[i + 1], color, 0.0, 0.7, 0.18)
		else:
			_bolt(points[i], points[i + 1], color, 0.35, 0.3)


## Une seule durée pour l'annonce et le trajet, y compris les regards et esprits.
static func travel_duration(kind: String, seconds: float) -> float:
	return 0.12 if kind == "regard" else seconds * (1.6 if kind == "esprit" else 1.0)


## Projectile du lanceur à la cible ; rend la main à l'arrivée.
func travel(kind: String, from: Vector3, to: Vector3, color: Color, seconds: float = 0.3) -> void:
	if kind in SpearProjection3D.TRAVEL:
		await SpearProjection3D.travel(self, kind, from, to, color, seconds)
		return
	if kind == "regard":
		_bolt(from, to, color, 0.0, 0.3, 0.05)
		await _wait(travel_duration(kind, seconds))
		return
	var size := {"fleche": 0.07, "boule_de_feu": 0.2, "goutte": 0.12, "esprit": 0.34, "fauve": 0.45}.get(kind, 0.15) as float
	var lift := {"esprit": 2.2, "goutte": 0.8, "boule_de_feu": 0.5, "fauve": 0.3}.get(kind, 0.15) as float
	if kind == "pierre":
		size = float(BattleMotions.data().pierre.taille)
		lift = float(BattleMotions.data().pierre.hauteur)
	var orb := _orb(kind, size, color)
	if kind == "pierre":
		var stone := StandardMaterial3D.new()
		stone.albedo_color = Color(String(BattleMotions.data().pierre.couleur))
		stone.roughness = 1.0
		orb.material_override = stone
	add_child(orb)
	orb.position = from
	if kind == "fleche":
		orb.mesh = ArmamentMesh.arrow()
		orb.material_override = null
		orb.look_at_from_position(from, to, Vector3.UP)
		orb.rotate_object_local(Vector3.RIGHT, -PI / 2)
	var trail: CPUParticles3D = null
	if kind == "harpon":
		orb.mesh = ArmamentMesh.mesh_for("harpon")
		orb.material_override = null
		orb.look_at_from_position(from, to, Vector3.UP)
		orb.rotate_object_local(Vector3.RIGHT, -PI / 2)
	_finish_orb(orb)
	if kind not in ["fleche", "pierre", "harpon"]:
		trail = _burst({"boule_de_feu": "flammes_main", "fauve": "flammes", "goutte": "eclaboussure"}.get(kind, "motes"), from, color, true)
	var duration := travel_duration(kind, seconds)
	var steps := 8
	var tw := create_tween()
	for i in range(1, steps + 1):
		var k := float(i) / steps
		var p := from.lerp(to, k) + Vector3.UP * lift * sin(PI * k)
		tw.tween_property(orb, "position", p, duration / steps / speed)
		if trail != null:
			tw.parallel().tween_property(trail, "position", p, duration / steps / speed)
	await tw.finished
	orb.queue_free()
	if trail != null:
		trail.emitting = false
		_free_later(trail, 1.0)


## Dernière retouche du projectile habillé ([BattleFx2D] : sans lumière).
func _finish_orb(_orb_node: MeshInstance3D) -> void:
	pass


## Corps d'un projectile : une bille de lumière (le 2D le peint, [BattleFx2D]).
func _orb(kind: String, size: float, color: Color) -> MeshInstance3D:
	var orb := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = size
	sphere.height = size * (2.0 if kind != "fleche" else 6.0)
	sphere.radial_segments = 12
	sphere.rings = 6
	orb.mesh = sphere
	orb.material_override = _shape(color, 1.0)
	return orb


## Éclair de tout l'écran, sous l'interface (impact lourd, attaque liée) ; rien en mouvements
## réduits (accessibilité).
func screen_flash(color: Color, alpha: float = 0.22) -> void:
	if reduced_motion or alpha <= 0.0:
		return
	var layer := CanvasLayer.new()
	var rect := ColorRect.new()
	rect.color = Color(color.lerp(Color.WHITE, 0.5), alpha)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	add_child(layer)
	var tw := create_tween()
	tw.tween_property(rect, "color:a", 0.0, 0.22 / speed).set_ease(Tween.EASE_OUT)
	tw.tween_callback(layer.queue_free)


## Dessine une fois chaque matériau devant la caméra (compilation des shaders au chargement :
## pas d'à-coup au premier coup, bug S24 du 9 décembre).
func prewarm() -> void:
	if camera == null:
		return
	var at := camera.position + -camera.basis.z * 3.0
	_warm_particle("eclat", at)
	var probe := MeshInstance3D.new()
	probe.mesh = FxMeshes.ring()
	probe.material_override = _shape(Color(1, 1, 1, 0.01), 0.01)
	probe.position = at
	probe.scale = Vector3.ONE * 0.05
	add_child(probe)
	_free_later(probe, 0.2)
	FxResidue.prewarm(self, at)
	# Effets peints : un matériau par image, préparés de même.
	var painted := FxPainted.painted()
	for kind: String in painted["particules"]:
		if FxParticles.BURSTS.has(kind):
			_warm_particle(kind, at)
	for form: String in painted["formes"]:
		var shape := MeshInstance3D.new()
		shape.mesh = FxMeshes.disc(0.05)
		shape.material_override = _shape(Color(1, 1, 1, 0.01), 0.01, form)
		shape.position = at
		add_child(shape)
		_free_later(shape, 0.2)


func _burst(kind: String, at: Vector3, color: Color, continuous: bool = false) -> CPUParticles3D:
	var p := FxParticles.make(kind, color, float(load.get("particules", 1.0)), speed, continuous)
	p.position = at
	add_child(p)
	p.emitting = true
	if not continuous:
		_free_later(p, p.lifetime + 0.3)
	return p


## Éclair (ou trait droit si [param jitter] est nul) de [param a] à [param b] : un cœur blanc
## et un halo de [param color], qui clignote puis s'éteint.
func _bolt(a: Vector3, b: Vector3, color: Color, jitter: float = 0.45, seconds: float = 0.3,
		width: float = 0.13) -> void:
	var eye := camera.global_position * global_transform if camera != null else Vector3(0, 4, 9)
	var segments := 10 if jitter > 0.0 else 2
	var root := Node3D.new()
	add_child(root)
	for flicker in 2 if jitter > 0.0 else 1:
		var pts := FxMeshes.bolt_points(a, b, segments, jitter * a.distance_to(b) * 0.08, _rng)
		var core := shape_node(FxMeshes.ribbon(pts, width, eye), Color(1, 1, 1, 0.95), Vector3.ZERO, root)
		var glow := shape_node(FxMeshes.ribbon(pts, width * 5.0, eye), Color(color, 0.45), Vector3.ZERO, root)
		if flicker == 1:
			core.hide()
			glow.hide()
			var tw := create_tween()
			tw.tween_interval(0.06 / speed)
			tw.tween_callback(core.show)
			tw.tween_callback(glow.show)
	var fade := create_tween()
	fade.tween_interval(seconds * 0.5 / speed)
	for child: MeshInstance3D in root.get_children():
		fade.parallel().tween_property(child.material_override, "albedo_color:a", 0.0, seconds * 0.5 / speed)
	fade.tween_callback(root.queue_free)


func _light(at: Vector3, color: Color, strength: float) -> void:
	if not bool(load.get("lumieres", true)):
		return
	var light := OmniLight3D.new()
	light.light_color = color.lerp(Color.WHITE, 0.3)
	light.light_energy = 2.6 * strength * (0.4 if reduced_motion else 1.0)
	light.omni_range = 4.5
	light.shadow_enabled = false
	add_child(light)
	light.position = at
	var tw := create_tween()
	tw.tween_property(light, "light_energy", 0.0, 0.3 / speed).set_ease(Tween.EASE_IN)
	tw.tween_callback(light.queue_free)


func shape_node(mesh: Mesh, color: Color, at: Vector3, parent: Node = self) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override = _shape(color, color.a, FxMeshes.form_of(mesh))
	parent.add_child(node)
	node.position = at
	return node


func face_camera(node: Node3D, roll_deg: float) -> void:
	if camera != null:
		node.global_basis = camera.global_basis
	node.rotate_object_local(Vector3.FORWARD, deg_to_rad(roll_deg))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / speed, false).timeout


func _free_later(node: Node, seconds: float) -> void:
	get_tree().create_timer(seconds / speed, false).timeout.connect(node.queue_free)


func _shape(color: Color, alpha: float, form: String = "") -> StandardMaterial3D:
	if _shape_mat == null:
		_shape_mat = FxParticles.additive(false)
	var base := FxPainted.shape_material(form)
	var mat := (base if base != null else _shape_mat).duplicate() as StandardMaterial3D
	mat.albedo_color = Color(color.r * GLOW, color.g * GLOW, color.b * GLOW, alpha)
	return mat


## Les rampes du feu/brume remplacent la couleur : réduire la rampe aussi, sur une copie.
func _warm_particle(kind: String, at: Vector3) -> void:
	var p := _burst(kind, at, Color(1, 1, 1, 0.01))
	p.color_ramp = p.color_ramp.duplicate()
	for i in p.color_ramp.get_point_count():
		var tint := p.color_ramp.get_color(i)
		tint.a *= 0.01
		p.color_ramp.set_color(i, tint)
