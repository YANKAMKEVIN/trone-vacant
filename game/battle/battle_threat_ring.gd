class_name BattleThreatRing
extends RefCounted
## Points 29 et 41 : pendant l'élan lisible d'un ennemi, un anneau rouge s'allume au sol sous chaque
## allié visé, pour savoir tout de suite qui va prendre le coup (et donc qui doit parer ou
## esquiver). Il pulse doucement pendant l'élan puis s'éteint juste après. Absent en 2D (les
## plaques s'en chargent) ; gardé à tous les niveaux de graphismes : c'est de la lecture de jeu,
## pas un décor. Mouvement réduit : pas de pulsation. Réglages [D] : `presentation.json` →
## « menace_au_sol ».

const NAME_PREFIX := "MenaceAuSol_"

static var _texture: GradientTexture2D
static var _material: StandardMaterial3D


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("menace_au_sol", {})


static func enabled(stage: BattleStage) -> bool:
	return not stage is BattleStage2D and bool(settings().get("actif", true))


## Allume l'anneau sous chaque cible de [param targets] pendant [param lead] s réelles ;
## rend les anneaux posés.
static func show(stage: BattleStage, targets: Array, lead: float) -> Array[MeshInstance3D]:
	var rings: Array[MeshInstance3D] = []
	if not enabled(stage):
		return rings
	var spec := settings()
	var speed := maxf(stage.speed, 0.01)
	var opacity := float(spec.get("opacite", 0.75))
	for uid: Variant in targets:
		var f := stage.figure(String(uid))
		if f == null:
			continue
		var ring := _ring(stage, String(uid), float(spec.get("rayon", 0.7)),
			Color(String(spec.get("couleur", "e0533d"))))
		ring.global_position = f.global_position + Vector3.UP * 0.02
		var mat := ring.material_override as StandardMaterial3D
		var appear := float(spec.get("apparition", 0.12)) / speed
		var hold := maxf(lead - appear, 0.0) + float(spec.get("tenue", 0.15)) / speed
		var tw := ring.create_tween()
		tw.tween_property(mat, "albedo_color:a", opacity, appear)
		tw.tween_interval(hold)
		tw.tween_property(mat, "albedo_color:a", 0.0, float(spec.get("extinction", 0.25)) / speed)
		tw.tween_callback(ring.queue_free)
		var pulse := float(spec.get("pulsation", 0.12))
		if not stage.reduced_motion and pulse > 0.0:
			var beat := float(spec.get("battement", 0.4)) / speed
			var pt := ring.create_tween().set_loops(maxi(int(ceil((appear + hold) / beat)), 1))
			pt.tween_property(ring, "scale", Vector3.ONE * (1.0 + pulse), beat * 0.5)
			pt.tween_property(ring, "scale", Vector3.ONE, beat * 0.5)
		rings.append(ring)
	return rings


## Matériau préparé au début du combat : aucune compilation au premier élan ennemi.
static func prewarm(stage: BattleStage, at: Vector3) -> void:
	if not enabled(stage):
		return
	var probe := _ring(stage, "essai", 0.05, Color(1, 1, 1))
	probe.position = at
	stage.get_tree().create_timer(0.2, false).timeout.connect(probe.queue_free)


static func _ring(stage: BattleStage, uid: String, radius: float, tint: Color) -> MeshInstance3D:
	var old := stage.get_node_or_null(NAME_PREFIX + uid.validate_node_name())
	if old != null:
		old.free()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2.ONE * radius * 2.0
	var node := MeshInstance3D.new()
	node.name = NAME_PREFIX + uid.validate_node_name()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := _base().duplicate() as StandardMaterial3D
	tint.a = 0.0
	mat.albedo_color = tint
	node.material_override = mat
	stage.add_child(node)
	return node


static func _base() -> StandardMaterial3D:
	if _material == null:
		if _texture == null:
			var ramp := Gradient.new()
			ramp.set_color(0, Color(1, 1, 1, 0))
			ramp.set_color(1, Color(1, 1, 1, 0))
			ramp.add_point(0.62, Color(1, 1, 1, 0))
			ramp.add_point(0.8, Color(1, 1, 1, 1))
			ramp.add_point(0.9, Color(1, 1, 1, 0.6))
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
