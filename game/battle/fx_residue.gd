class_name FxResidue
extends RefCounted
## Points 37-38 : le sol garde la trace d'un impact lourd (poussière tassée, brûlure de foudre
## ou de feu), puis elle s'éteint lentement au lieu de disparaître d'un coup. Un disque plat
## par impact, sans ombre ni lumière ; au plus « max » traces à la fois (la plus ancienne
## s'efface). Absent en 2D et au niveau de graphismes bas (« detail »). Réglages [D] :
## `presentation.json` → « residus ».

const META: StringName = &"residus_sol"

static var _texture: GradientTexture2D
static var _material: StandardMaterial3D


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("residus", {})


## Style de trace laissé par l'effet [param kind] ("" : aucun).
static func style_of(kind: String) -> String:
	return String(settings().get("par_impact", {}).get(kind, ""))


static func enabled(fx: BattleFx) -> bool:
	return not fx is BattleFx2D and bool(fx.load.get("detail", false)) \
		and bool(settings().get("actif", true))


## Pose la trace de [param kind] au sol, sous [param at] (pieds) ; null si aucune.
static func spawn(fx: BattleFx, kind: String, at: Vector3, color: Color) -> MeshInstance3D:
	var style := style_of(kind)
	if style.is_empty() or not enabled(fx):
		return null
	var spec: Dictionary = settings().get("styles", {}).get(style, {})
	var tint := Color(String(spec.get("couleur", "3a2f27")))
	tint = tint.lerp(color, float(spec.get("teinte", 0.0)))
	tint.a = float(spec.get("opacite", 0.4))
	var disc := _disc(fx, tint, float(spec.get("rayon", 0.8)))
	disc.position = at + Vector3.UP * 0.015
	disc.rotation.y = randf() * TAU
	_track(fx, disc)
	var hold := float(spec.get("tenue", 1.0)) / fx.speed
	var fade := float(spec.get("extinction", 2.0)) / fx.speed
	var tw := disc.create_tween()
	tw.tween_interval(hold)
	tw.tween_property(disc.material_override, "albedo_color:a", 0.0, fade).set_ease(Tween.EASE_IN)
	tw.tween_callback(disc.queue_free)
	return disc


## Matériau préparé au début du combat : aucune compilation au premier impact.
static func prewarm(fx: BattleFx, at: Vector3) -> void:
	if not enabled(fx):
		return
	var probe := _disc(fx, Color(1, 1, 1, 0.01), 0.05)
	probe.position = at
	fx.get_tree().create_timer(0.2, false).timeout.connect(probe.queue_free)


static func _disc(fx: BattleFx, tint: Color, radius: float) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2.ONE * radius * 2.0
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := _base().duplicate() as StandardMaterial3D
	mat.albedo_color = tint
	node.material_override = mat
	fx.add_child(node)
	return node


static func _base() -> StandardMaterial3D:
	if _material == null:
		if _texture == null:
			var ramp := Gradient.new()
			ramp.set_color(0, Color(1, 1, 1, 1))
			ramp.set_color(1, Color(1, 1, 1, 0))
			ramp.add_point(0.55, Color(1, 1, 1, 0.75))
			_texture = GradientTexture2D.new()
			_texture.gradient = ramp
			_texture.fill = GradientTexture2D.FILL_RADIAL
			_texture.fill_from = Vector2(0.5, 0.5)
			_texture.fill_to = Vector2(1.0, 0.5)
			_texture.width = 64
			_texture.height = 64
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material.albedo_texture = _texture
		_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return _material


static func _track(fx: BattleFx, disc: MeshInstance3D) -> void:
	var live: Array = fx.get_meta(META, []).filter(func(n: Variant) -> bool: return is_instance_valid(n))
	live.append(disc)
	while live.size() > int(settings().get("max", 6)):
		(live.pop_front() as Node).queue_free()
	fx.set_meta(META, live)
