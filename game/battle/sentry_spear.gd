class_name SentrySpear
extends Node3D
## La lance d'une sentinelle hors combat : tenue verticale à côté de la main, talon au sol ; en
## course, tenue à la main, pointe vers l'avant et le haut (`course.angle_deg`, [SentryPost]).
## L'arme est celle de `armes_combat.json`, comme au combat ([BattleEquipment]).

var skeleton: Skeleton3D
var bone: int = -1
## Distance du talon à la prise (m).
var grip_height: float = 0.65
## En course : la lance suit la main, talon décollé, penchée vers l'avant.
var carried: bool = false


## Pose sous [param figure] la lance [param weapon] dans la main [param side] ; null sans squelette.
static func give(figure: Node3D, weapon: String, side: String) -> SentrySpear:
	var spec: Dictionary = ArmamentMesh.data().armes.get(weapon, {})
	var skeleton := BattleEquipment.skeleton_of(figure)
	if spec.is_empty() or skeleton == null:
		return null
	var spear := SentrySpear.new()
	spear.name = "Lance"
	spear.skeleton = skeleton
	spear.bone = DialoguePose.bone_of(skeleton, side)
	var size := float(figure.get_meta("taille", 1.7)) / 1.7
	spear.grip_height = float(spec.longueur) * 0.35 * size
	var mesh := MeshInstance3D.new()
	mesh.mesh = ArmamentMesh.mesh_for(weapon)
	mesh.scale = Vector3.ONE * size
	mesh.layers = 3
	spear.add_child(mesh)
	figure.add_child(spear)
	return spear


func _process(_delta: float) -> void:
	if bone < 0 or not is_visible_in_tree():
		return
	var hand := skeleton.global_transform * skeleton.get_bone_global_pose(bone).origin
	var figure := get_parent() as Node3D
	# Repère du garde, qui regarde vers −z : la hampe (+y) bascule vers l'avant pendant la course.
	var lift := float((ArmamentMesh.data().get("course", {}) as Dictionary).get("angle_deg", 35.0))
	basis = Basis(Vector3.RIGHT, deg_to_rad(lift - 90.0)) if carried else Basis.IDENTITY
	global_position = Vector3(hand.x, hand.y if carried else figure.global_position.y + grip_height, hand.z)
