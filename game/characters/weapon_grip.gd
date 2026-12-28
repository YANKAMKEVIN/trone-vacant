class_name WeaponGrip
extends SkeletonModifier3D
## Doigts fermés sur le manche, après l'animation : les clips laissent la main ouverte, et l'arme se
## lisait tenue du plat de la main. Données : `data/personnages/mains.json` (`prise`), par corps ;
## un corps absent garde ses doigts d'avant. Posé et retiré par [BattleEquipment].

const PATH: String = "res://data/personnages/mains.json"
const NAME: String = "PriseArme"
const PREFIX: String = "mixamorig_"

## Flexion absolue des trois phalanges, en degrés.
var angles: Array = []
## Côtés fermés : « Right », « Left ».
var sides: Array[String] = []

static var _data: Dictionary = {}


## Prise de [param body_id], ou {} : `doigts_deg` et `decalage_m`.
static func spec_of(body_id: String) -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return (_data.get("mains", {}) as Dictionary).get(body_id, {}).get("prise", {})


## Place du manche dans la main de [param body_id] ; [param fallback] : celle de l'arme.
static func offset_of(body_id: String, fallback: Array) -> Vector3:
	var place: Array = spec_of(body_id).get("decalage_m", fallback)
	return Vector3(float(place[0]), float(place[1]), float(place[2]))


## Ferme les mains [param hands] (« RightHand »…) de [param skeleton] ; liste vide : les rouvre.
static func close(skeleton: Skeleton3D, body_id: String, hands: Array[String]) -> WeaponGrip:
	var grip := skeleton.get_node_or_null(NAME) as WeaponGrip
	var spec := spec_of(body_id)
	if hands.is_empty() or spec.is_empty():
		if grip != null:
			skeleton.remove_child(grip)
			grip.queue_free()
		return null
	if grip == null:
		grip = WeaponGrip.new()
		grip.name = NAME
		skeleton.add_child(grip)
	grip.angles = spec.get("doigts_deg", [])
	grip.sides.assign(hands.map(func(hand: String) -> String: return hand.trim_suffix("Hand")))
	return grip


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	for side in sides:
		for joint in angles.size():
			var bone := skeleton.find_bone("%s%sHandIndex%d" % [PREFIX, side, joint + 1])
			if bone >= 0:
				skeleton.set_bone_pose_rotation(bone,
					Quaternion(Vector3.RIGHT, deg_to_rad(float(angles[joint]))))
