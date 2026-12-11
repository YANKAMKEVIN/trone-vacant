class_name FootAligner
extends SkeletonModifier3D
## Remet droits les pieds d'un personnage Mixamo après l'animation ([FootAlignment]) : deux os
## par image, rien d'autre (coût négligeable au niveau bas). Réglages : section `pieds` de
## `data/player/locomotion.json` (ou `pieds` de l'entrée du personnage dans `modeles.json`, réglages par défaut sinon).
## Les bêtes (squelette maison, sans os `mixamorig`) n'en ont pas.

## Usages de [CharacterModel] où les pieds sont redressés (ailleurs : la pose d'origine).
const GAIT_USAGES: Array[String] = ["walk", "run"]

## Ouverture maximale gardée (degrés) et correction maximale (degrés) : [D] par défaut.
var max_out_deg: float = 6.0
var max_fix_deg: float = 30.0
## Angle minimal tibia-pied (degrés) : le pied ne se tend pas plus (palme évitée) [D].
var min_ankle_deg: float = 45.0
## Dernière ouverture et dernier angle tibia-pied après correction (degrés, gauche puis
## droite) : pour les tests.
var last_out_deg: Vector2 = Vector2.ZERO
var last_ankle_deg: Vector2 = Vector2.ZERO

var _legs: Array[Dictionary] = []


## Pose le correcteur sous [param skeleton] (sans effet si les os manquent ou si [param data]
## a `actif` à false). Rend le correcteur, ou null.
static func attach(skeleton: Skeleton3D, data: Dictionary) -> FootAligner:
	if skeleton == null or not bool(data.get("actif", true)):
		return null
	var aligner := FootAligner.new()
	aligner.name = "PiedsDroits"
	aligner.max_out_deg = float(data.get("ouverture_max_deg", 6.0))
	aligner.max_fix_deg = float(data.get("correction_max_deg", 30.0))
	aligner.min_ankle_deg = float(data.get("cheville_min_deg", 45.0))
	if not aligner._find_legs(skeleton):
		aligner.free()
		return null
	skeleton.add_child(aligner)
	return aligner


func _find_legs(skeleton: Skeleton3D) -> bool:
	_legs.clear()
	for side_name: String in ["Left", "Right"]:
		var ids := []
		for part: String in ["Leg", "Foot", "ToeBase"]:
			var id := skeleton.find_bone("mixamorig_%s%s" % [side_name, part])
			if id < 0:
				id = skeleton.find_bone("mixamorig:%s%s" % [side_name, part])
			ids.append(id)
		if ids.has(-1):
			return false
		_legs.append({"side": 1.0 if side_name == "Left" else -1.0,
			"knee": ids[0], "foot": ids[1], "toe": ids[2]})
	return true


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	var max_out := deg_to_rad(max_out_deg)
	var max_fix := deg_to_rad(max_fix_deg)
	var min_ankle := deg_to_rad(min_ankle_deg)
	var outs: Array[float] = []
	var ankles: Array[float] = []
	for leg: Dictionary in _legs:
		var knee := skeleton.get_bone_global_pose(leg.knee)
		var foot := skeleton.get_bone_global_pose(leg.foot)
		var toe_local := skeleton.get_bone_pose_position(leg.toe)
		var toe := foot.basis * toe_local
		var shin := foot.origin - knee.origin
		var lifted := FootAlignment.lift(shin, toe, min_ankle)
		if lifted.angle > 0.0:
			foot.basis = Basis(lifted.axis, lifted.angle) * foot.basis
			toe = foot.basis * toe_local
		var angle := FootAlignment.correction(shin, toe, leg.side, max_out, max_fix)
		if angle != 0.0:
			foot.basis = Basis(shin.normalized(), angle) * foot.basis
			toe = foot.basis * toe_local
		if lifted.angle > 0.0 or angle != 0.0:
			skeleton.set_bone_global_pose(leg.foot, foot)
		outs.append(rad_to_deg(FootAlignment.outward_angle(toe, leg.side)))
		ankles.append(rad_to_deg(FootAlignment.ankle_angle(shin, toe)))
	if outs.size() == 2:
		last_out_deg = Vector2(outs[0], outs[1])
		last_ankle_deg = Vector2(ankles[0], ankles[1])
