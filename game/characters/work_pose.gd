class_name WorkPose
extends SkeletonModifier3D
## Geste de travail posé par-dessus le repos d'un habitant : piler, vendre, tisser, réparer, saluer. Les
## os tournent dans l'espace du squelette (comme [IdleLife]), donc le même geste va à tous les corps.
## Réglages : `data/monde/gestes_habitants.json` : par os, axe, angle de base, amplitude, phase (degrés).

const PATH: String = "res://data/monde/gestes_habitants.json"
const PREFIX: String = "mixamorig_"
const AXES := {"x": Vector3.RIGHT, "y": Vector3.UP, "z": Vector3.BACK}

static var _data: Dictionary = {}

var gesture: String = ""
var weight: float = 0.0
var phase: float = 0.0
## Regard vers le héros, en radians (0 : devant lui).
var look: float = 0.0
var _look_now: float = 0.0
var _clock: float = 0.0
var _playing: String = ""


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func attach(skeleton: Skeleton3D, id: String) -> WorkPose:
	if skeleton == null or skeleton.find_bone(PREFIX + "Spine") < 0:
		return null
	var pose := WorkPose.new()
	pose.name = "Geste"
	pose.phase = float(id.hash() % 1000) / 1000.0
	skeleton.add_child(pose)
	return pose


## Une sentinelle tient déjà sa posture lors d'une reprise ; pas de bras qui se lève au chargement.
func hold(id: String) -> void:
	gesture = id
	_playing = id
	weight = 0.0 if id.is_empty() else 1.0


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	_clock += delta
	if gesture != _playing:
		weight = move_toward(weight, 0.0, delta * 3.0)
		if weight <= 0.0:
			_playing = gesture
	else:
		weight = move_toward(weight, 1.0 if not gesture.is_empty() else 0.0, delta * 2.0)
	var spec: Dictionary = (data().get("gestes", {}) as Dictionary).get(_playing, {})
	var beat := (_clock / maxf(float(spec.get("periode", 1.0)), 0.1) + phase) * TAU
	for part: Array in spec.get("os", []):
		# [os, axe, base, amplitude, phase, pointe] : `pointe` > 1 donne un coup sec, pas une balançoire.
		var wave := sin(beat + deg_to_rad(float(part[4])))
		var sharp := float(part[5]) if part.size() > 5 else 1.0
		wave = signf(wave) * pow(absf(wave), sharp)
		_twist(skeleton, str(part[0]), AXES[str(part[1])], deg_to_rad(float(part[2]) + float(part[3]) * wave) * weight)
	_look_now = lerp_angle(_look_now, look, clampf(delta * 4.0, 0.0, 1.0))
	if absf(_look_now) > 0.01:
		_twist(skeleton, "Neck", Vector3.UP, _look_now * 0.45)
		_twist(skeleton, "Head", Vector3.UP, _look_now * 0.55)


func _twist(skeleton: Skeleton3D, bone_name: String, axis: Vector3, angle: float) -> void:
	var bone := skeleton.find_bone(PREFIX + bone_name)
	if bone < 0:
		return
	var parent := skeleton.get_bone_parent(bone)
	var frame := skeleton.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis()
	var offset := frame.inverse() * Basis(axis, angle) * frame
	skeleton.set_bone_pose_rotation(bone, (offset * Basis(skeleton.get_bone_pose_rotation(bone))).get_rotation_quaternion())
