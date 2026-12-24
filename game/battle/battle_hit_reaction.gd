class_name BattleHitReaction
extends SkeletonModifier3D
## Choc additif sur le haut du corps : conserve le clip, les mains et les appuis du porteur.
## Aucun déplacement de la racine ; les jambes ne participent pas à la rotation du buste.

var last_head: Vector3 = Vector3.ZERO
var last_chest: Vector3 = Vector3.ZERO
var last_angle: float = 0.0
var _figure: Node3D
var _bones: Array[int] = []
var _weights: Array[float] = []
var _chest: int = -1
var _head: int = -1
var _from: Vector3 = Vector3.ZERO
var _goal: Vector3 = Vector3.ZERO
var _current: Vector3 = Vector3.ZERO
var _clock: float = 0.0
var _rate: float = 1.0
var _spec: Dictionary = {}
var _blocked: bool = false


static func of(figure: Node3D) -> BattleHitReaction:
	var sk := BattleEquipment.skeleton_of(figure)
	if sk == null:
		return null
	var existing := sk.get_node_or_null("ReactionImpact") as BattleHitReaction
	if existing != null:
		return existing
	var reaction := BattleHitReaction.new()
	reaction.name = "ReactionImpact"
	reaction._figure = figure
	for part: Dictionary in ReactionFeedback.data().corps.os:
		var id := DialoguePose.bone_of(sk, String(part.bone_id))
		if id >= 0:
			reaction._bones.append(id)
			reaction._weights.append(float(part.poids))
	reaction._chest = DialoguePose.bone_of(sk, "Spine2")
	reaction._head = DialoguePose.bone_of(sk, "Head")
	if reaction._chest < 0 or reaction._head < 0:
		reaction.free()
		return null
	reaction.active = false
	sk.add_child(reaction)
	# Avant les tissus ; les correcteurs de pieds n'affectent pas les os du buste.
	sk.move_child(reaction, 0)
	return reaction


static func stop(figure: Node3D, terminal: bool = false) -> void:
	var sk := BattleEquipment.skeleton_of(figure)
	var reaction := sk.get_node_or_null("ReactionImpact") as BattleHitReaction if sk != null else null
	if reaction != null:
		reaction.active = false
		reaction._blocked = terminal
		reaction._current = Vector3.ZERO
		reaction.last_angle = 0.0


## Bêtes, objets et 2D : leur clip, puis le recul de [BeastHitReaction] en 3D, la secousse en 2D.
static func legacy(stage: BattleStage, uid: String, figure: Node3D, strong: bool,
		source: Vector3 = Vector3.INF) -> void:
	stage.play_clip(uid, "coup_recu")
	if not stage is BattleStage2D:
		BeastHitReaction.play(stage, figure, source, strong)
		return
	var home := stage.home_of(uid).origin if stage is BattleStage2D else figure.position
	var amp := 0.16 if strong else 0.08
	var tw := stage.create_tween()
	for i in 3:
		tw.tween_property(figure, "position",
			home + Vector3(amp * (1 - 2 * (i % 2)), 0, 0), 0.04 / stage.speed)
	tw.tween_property(figure, "position", home, 0.05 / stage.speed)


func play(source: Vector3, strong: bool, rate: float, reduced: bool) -> void:
	if _blocked:
		return
	_spec = ImpactResponse.spec(strong).duplicate()
	if _figure.has_meta("reaction_duel_adulte"):
		var own: Dictionary = _figure.get_meta("reaction_duel_adulte")
		var flexion := maxf(float(_spec.flexion_deg), float(own.flexion_deg)) if strong else float(own.flexion_deg)
		_spec.merge(own, true)
		_spec.flexion_deg = flexion
		_figure.remove_meta("reaction_duel_adulte")
	if _figure.has_meta("reaction_percee_foudre"):
		var charged := (_figure.get_meta("reaction_percee_foudre") as Dictionary).duplicate(true)
		charged.flexion_deg = maxf(float(charged.flexion_deg), float(_spec.flexion_deg))
		charged.torsion_deg = maxf(float(charged.torsion_deg), float(_spec.torsion_deg))
		_spec.merge(charged, true)
	_rate = maxf(rate, 0.01)
	var push := ImpactResponse.away(_figure.global_position, source, _figure.global_basis)
	var scale_ := float(ReactionFeedback.data().corps.mouvements_reduits) if reduced else 1.0
	var tilt := Vector3.UP.cross(push) * deg_to_rad(float(_spec.flexion_deg))
	var local := _figure.global_basis.orthonormalized().inverse() * push
	var twist := Vector3.UP * deg_to_rad(float(_spec.torsion_deg)) * local.x
	_from = _current if active else Vector3.ZERO
	var signed_twist := Vector3.UP * deg_to_rad(float(_spec.get("torsion_fixe_deg", 0.0)))
	var roll := _figure.global_basis.z.normalized() * deg_to_rad(float(_spec.get("roulis_deg", 0.0)))
	_goal = (tilt + twist + signed_twist + roll) * scale_
	_clock = 0.0
	active = true


func _process_modification_with_delta(delta: float) -> void:
	_clock += delta * _rate
	if _clock >= ImpactResponse.duration(_spec):
		active = false
		_current = Vector3.ZERO
		last_angle = 0.0
		return
	var attack := float(_spec.absorption_s)
	if _clock < attack:
		_current = _from.lerp(_goal, ImpactResponse.envelope(_clock, _spec))
	else:
		_current = _goal * ImpactResponse.envelope(_clock, _spec)
	last_angle = _current.length()
	var sk := get_skeleton()
	var axis := sk.global_basis.orthonormalized().inverse() * _current.normalized()
	if last_angle > 0.00001:
		for i in _bones.size():
			var pose := sk.get_bone_global_pose(_bones[i])
			pose.basis = Basis(axis, last_angle * _weights[i]) * pose.basis
			sk.set_bone_global_pose(_bones[i], pose)
	last_chest = sk.to_global(sk.get_bone_global_pose(_chest).origin)
	last_head = sk.to_global(sk.get_bone_global_pose(_head).origin)
