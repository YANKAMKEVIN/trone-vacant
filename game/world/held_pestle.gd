class_name HeldPestle
extends MeshInstance3D
## Pilon tenu à deux mains par qui pile le mil ([VillageLife], geste « piler ») : il part du mortier et passe
## entre les deux mains, quel que soit le corps ; il monte et retombe donc avec elles.

const LONG: float = 1.35
## Fond du mortier devant la personne : distance et hauteur (m) [D].
const BOWL := Vector2(0.78, 0.62)

## Attaches aux mains : elles seules voient le geste posé par [WorkPose] après l'animation.
var _hands: Array[BoneAttachment3D] = []


static func attach(body: Node3D, frame: Skeleton3D) -> HeldPestle:
	if frame == null or frame.find_bone("mixamorig_LeftHand") < 0:
		return null
	var pestle := HeldPestle.new()
	pestle.name = "Pilon"
	for bone: String in ["mixamorig_LeftHand", "mixamorig_RightHand"]:
		var hand := BoneAttachment3D.new()
		hand.name = "Prise_" + bone
		frame.add_child(hand)
		hand.bone_name = bone
		pestle._hands.append(hand)
	var shape := CylinderMesh.new()
	shape.top_radius = 0.032
	shape.bottom_radius = 0.055
	shape.height = LONG
	shape.radial_segments = 8
	shape.rings = 1
	pestle.mesh = shape
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("6b4a30")
	wood.roughness = 0.9
	pestle.material_override = wood
	body.add_child(pestle)
	return pestle


func _process(_delta: float) -> void:
	var body := get_parent() as Node3D
	var middle := Vector3.ZERO
	for hand in _hands:
		middle += hand.global_position * 0.5
	var bowl := body.global_transform * Vector3(0.0, BOWL.y, -BOWL.x)
	var up := (middle - bowl).normalized()
	if up.y < 0.3:
		return
	var side := up.cross(body.global_basis.z).normalized()
	# Les mains tiennent le tiers haut : le bas du pilon suit leur va-et-vient.
	global_transform = Transform3D(Basis(side, up, side.cross(up)), middle + up * (0.42 - LONG * 0.5))
