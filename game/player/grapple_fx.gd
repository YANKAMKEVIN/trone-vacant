class_name GrappleFx
extends Node3D
## Effets de l'accroche (grappin) : un signal lumineux sur le héros avant le geste, puis la corde
## tendue du héros au point d'ancrage pendant le balancier. Volumes simples, sans ombre ni
## particules (coût mobile minime) ; la couleur est celle du signal de commande (turquoise).

const COLOR := Color("5fe8d6")
const HAND_HEIGHT: float = 1.1

var _halo: MeshInstance3D
var _rope: MeshInstance3D
var _glow: OmniLight3D


static func create() -> GrappleFx:
	var fx := GrappleFx.new()
	fx.name = "Accroche"
	fx._halo = _ring(0.45, 0.04)
	fx._halo.position.y = HAND_HEIGHT
	fx._halo.visible = false
	fx.add_child(fx._halo)
	fx._glow = OmniLight3D.new()
	fx._glow.light_color = COLOR
	fx._glow.omni_range = 3.0
	fx._glow.shadow_enabled = false
	fx._glow.position.y = HAND_HEIGHT
	fx._glow.light_energy = 0.0
	fx.add_child(fx._glow)
	var rope := CylinderMesh.new()
	rope.top_radius = 0.025
	rope.bottom_radius = 0.025
	rope.height = 1.0
	rope.radial_segments = 6
	rope.rings = 1
	fx._rope = MeshInstance3D.new()
	fx._rope.mesh = rope
	fx._rope.material_override = _glowing()
	fx._rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx._rope.top_level = true
	fx._rope.visible = false
	fx.add_child(fx._rope)
	return fx


## Anneau d'ancrage posé à [param at] (le point que le héros vise), allumé en permanence.
static func make_anchor() -> MeshInstance3D:
	var ring := _ring(0.3, 0.05)
	ring.name = "PointAccroche"
	ring.rotation.x = PI / 2.0
	return ring


## Signal avant l'action : [param amount] de 0 (éteint) à 1 (plein) ; l'anneau se resserre sur
## le héros en grossissant sa lumière.
func pulse(amount: float) -> void:
	_halo.visible = amount > 0.0
	_halo.scale = Vector3.ONE * lerpf(1.8, 1.0, clampf(amount, 0.0, 1.0))
	_glow.light_energy = 2.5 * clampf(amount, 0.0, 1.0)


## Corde du héros (en [param from]) au point [param to] ; [param on] faux : rangée.
func rope(on: bool, from: Vector3 = Vector3.ZERO, to: Vector3 = Vector3.ZERO) -> void:
	_rope.visible = on
	if not on:
		return
	var length := maxf(from.distance_to(to), 0.01)
	_rope.scale = Vector3(1.0, length, 1.0)
	_rope.global_position = from.lerp(to, 0.5)
	var up := (to - from).normalized()
	var axis := Vector3.UP.cross(up)
	if axis.length() > 0.001:
		_rope.global_transform.basis = Basis(axis.normalized(), Vector3.UP.angle_to(up)) \
			* Basis.from_scale(Vector3(1.0, length, 1.0))


func clear() -> void:
	pulse(0.0)
	rope(false)


static func _ring(radius: float, thickness: float) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - thickness
	torus.outer_radius = radius
	torus.rings = 16
	torus.ring_segments = 6
	var node := MeshInstance3D.new()
	node.mesh = torus
	node.material_override = _glowing()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


static func _glowing() -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = COLOR
	return look
