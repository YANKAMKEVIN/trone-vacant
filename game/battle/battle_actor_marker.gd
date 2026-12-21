class_name BattleActorMarker
extends RefCounted
## Point 71 : l'acteur actif se reconnaît aussi sur la scène, pas seulement dans l'ordre des
## tours. Pendant que le joueur choisit l'action d'un héros, un anneau doré respire au sol sous
## ce héros ; il s'éteint dès que l'action part. Distinct des anneaux de cible (blancs, sous les
## ennemis) et de l'anneau de menace (rouge). Absent en 2D (la planche du héros actif est déjà
## mise en avant). Mouvement réduit : anneau fixe. Réglages [D] : `presentation.json` →
## « marqueur_tour ».

const NODE_NAME := "MarqueurTour"

static var _texture: GradientTexture2D


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("marqueur_tour", {})


static func enabled(stage: BattleStage) -> bool:
	return stage != null and not stage is BattleStage2D and bool(settings().get("actif", true))


## Allume le marqueur sous [param uid] ; null s'il n'y a rien à marquer.
static func show(stage: BattleStage, uid: String) -> MeshInstance3D:
	if not enabled(stage):
		return null
	var f := stage.figure(uid)
	if f == null:
		hide(stage)
		return null
	var spec := settings()
	var node := _node(stage, float(spec.get("rayon", 0.62)), Color(String(spec.get("couleur", "e8c66a"))))
	node.global_position = f.global_position + Vector3.UP * 0.018
	node.visible = true
	node.scale = Vector3.ONE
	var mat := node.material_override as StandardMaterial3D
	mat.albedo_color.a = float(spec.get("opacite", 0.8))
	_stop(node)
	if not stage.reduced_motion:
		var beat := float(spec.get("respiration", 1.6))
		var amp := float(spec.get("amplitude", 0.06))
		var tw := node.create_tween().set_loops()
		tw.tween_property(node, "scale", Vector3.ONE * (1.0 + amp), beat * 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(node, "scale", Vector3.ONE, beat * 0.5).set_trans(Tween.TRANS_SINE)
		node.set_meta(&"respiration", tw)
	return node


## Éteint le marqueur (l'action part, ou ce n'est plus le tour d'un héros).
static func hide(stage: BattleStage) -> void:
	if stage == null:
		return
	var node := stage.get_node_or_null(NODE_NAME) as MeshInstance3D
	if node != null:
		_stop(node)
		node.visible = false


static func _stop(node: Node) -> void:
	# get_meta(clé, null) se plaint quand la clé manque : null n'est pas une valeur par défaut.
	if not node.has_meta(&"respiration"):
		return
	var tw: Variant = node.get_meta(&"respiration")
	if tw is Tween and (tw as Tween).is_valid():
		(tw as Tween).kill()
	node.remove_meta(&"respiration")


static func _node(stage: BattleStage, radius: float, tint: Color) -> MeshInstance3D:
	var node := stage.get_node_or_null(NODE_NAME) as MeshInstance3D
	if node != null:
		return node
	var mesh := PlaneMesh.new()
	mesh.size = Vector2.ONE * radius * 2.0
	node = MeshInstance3D.new()
	node.name = NODE_NAME
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_texture = _ring_texture()
	mat.albedo_color = tint
	node.material_override = mat
	stage.add_child(node)
	return node


static func _ring_texture() -> GradientTexture2D:
	if _texture == null:
		var ramp := Gradient.new()
		ramp.set_color(0, Color(1, 1, 1, 0))
		ramp.set_color(1, Color(1, 1, 1, 0))
		ramp.add_point(0.7, Color(1, 1, 1, 0))
		ramp.add_point(0.84, Color(1, 1, 1, 1))
		ramp.add_point(0.92, Color(1, 1, 1, 0.35))
		_texture = GradientTexture2D.new()
		_texture.gradient = ramp
		_texture.fill = GradientTexture2D.FILL_RADIAL
		_texture.fill_from = Vector2(0.5, 0.5)
		_texture.fill_to = Vector2(1.0, 0.5)
		_texture.width = 64
		_texture.height = 64
	return _texture
