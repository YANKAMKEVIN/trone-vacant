class_name DialoguePose
extends SkeletonModifier3D
## Posture et regard d'un personnage pendant un dialogue, ajoutés par-dessus son animation
## (repos ou parler) : le buste, le cou, la tête et les épaules prennent l'humeur de la réplique
## (`humeurs` de `data/recit/mise_en_scene.json`), la tête se tourne vers celui à qui il parle,
## et un hochement marque le début de la réplique. Cinq os par image, rien d'autre.
##
## Les angles sont donnés dans le repère du personnage ([member frame] : −z devant, x à droite) :
## penche = vers l'avant, tourne = vers sa gauche, incline = vers son épaule droite.
## Hors dialogue, tout revient à zéro et le correcteur ne touche plus aux os.

const PARTS: Dictionary = {"buste": ["Spine2", "Spine1"], "cou": ["Neck"], "tete": ["Head"]}
## Durée du hochement du début de réplique (s) [D].
const ACCENT_S: float = 0.45
## Vitesse à laquelle la posture rejoint son but (1/s) [D].
const RATE: float = 4.0

## Nœud qui donne le repère du personnage (son corps tourné vers son regard).
var frame: Node3D
## But de la posture : partie → Vector3(penche, tourne, incline) en degrés ; « epaules » : float.
var goal: Dictionary = {}
var current: Dictionary = {}
var shrug_goal: float = 0.0
var shrug: float = 0.0
## Point du monde regardé (INF : regard droit devant).
var look_target: Vector3 = Vector3.INF
var look_limits: Vector2 = Vector2(55.0, 20.0)
var look_rate: float = 5.0
## Regard actuel (tourne, penche) en degrés.
var look: Vector2 = Vector2.ZERO
## Axe haut de l'os de la tête dans le monde, après la dernière retouche (pour les tests : les
## retouches d'un SkeletonModifier3D ne se relisent pas hors de lui).
var last_head_up: Vector3 = Vector3.ZERO
var _accent: float = 0.0
var _accent_t: float = ACCENT_S
var _bones: Dictionary = {}
var _shoulders: Vector2i = Vector2i(-1, -1)


## Pose le correcteur sous [param skeleton], dans le repère de [param body]. Null sans les os
## Mixamo du buste, du cou et de la tête (bêtes). [param node_name] : un autre nom donne un
## correcteur distinct (les regards du combat ne prennent pas celui des dialogues).
static func attach(skeleton: Skeleton3D, body: Node3D, node_name: String = "PostureDialogue") -> DialoguePose:
	if skeleton == null or body == null:
		return null
	var existing := skeleton.get_node_or_null(node_name)
	if existing is DialoguePose:
		return existing
	var pose := DialoguePose.new()
	pose.name = node_name
	pose.frame = body
	if not pose._find_bones(skeleton):
		pose.free()
		return null
	var look_data: Dictionary = DialogueCut.shared().get("regard", {})
	pose.look_limits = Vector2(float(look_data.get("tourne_max_deg", 55.0)),
		float(look_data.get("penche_max_deg", 20.0)))
	pose.look_rate = float(look_data.get("vitesse", 5.0))
	skeleton.add_child(pose)
	return pose


static func bone_of(skeleton: Skeleton3D, bone: String) -> int:
	var id := skeleton.find_bone("mixamorig_" + bone)
	return id if id >= 0 else skeleton.find_bone("mixamorig:" + bone)


func _find_bones(skeleton: Skeleton3D) -> bool:
	for part: String in PARTS:
		for bone: String in PARTS[part]:
			var id := bone_of(skeleton, bone)
			if id >= 0:
				_bones[part] = id
				break
		if not _bones.has(part):
			return false
	_shoulders = Vector2i(bone_of(skeleton, "LeftShoulder"), bone_of(skeleton, "RightShoulder"))
	return true


## Prend la posture [param posture] (une entrée de `humeurs`) avec le poids [param weight].
func set_posture(posture: Dictionary, weight: float = 1.0) -> void:
	goal.clear()
	for part: String in PARTS:
		var angles: Dictionary = posture.get(part, {})
		goal[part] = Vector3(float(angles.get("penche", 0.0)), float(angles.get("tourne", 0.0)),
			float(angles.get("incline", 0.0))) * weight
	shrug_goal = float(posture.get("epaules", 0.0)) * weight


## Hochement de [param degrees] au début d'une réplique (négatif : la tête se relève).
func accent(degrees: float) -> void:
	_accent = degrees
	_accent_t = 0.0


## Regarde [param point] (monde) ; INF : droit devant.
func look_at_point(point: Vector3) -> void:
	look_target = point


## Fin du dialogue : tout revient au repos.
func release() -> void:
	set_posture({}, 0.0)
	look_target = Vector3.INF


## Vrai tant que la posture ou le regard n'est pas revenu au repos.
func is_engaged() -> bool:
	if look_target != Vector3.INF or look.length() > 0.2 or absf(shrug) > 0.1 or _accent_t < ACCENT_S:
		return true
	for part: String in current:
		if (current[part] as Vector3).length() > 0.1 or (goal.get(part, Vector3.ZERO) as Vector3).length() > 0.0:
			return true
	return false


## Regard voulu (tourne, penche) en degrés vers [param point], borné ; la tête est en
## [param head] (monde), le repère du personnage est [param basis].
static func look_angles(head: Vector3, point: Vector3, basis: Basis, limits: Vector2) -> Vector2:
	var dir := basis.orthonormalized().inverse() * (point - head)
	var flat := Vector2(dir.x, dir.z).length()
	if flat < 0.001 and absf(dir.y) < 0.001:
		return Vector2.ZERO
	var yaw := rad_to_deg(atan2(-dir.x, -dir.z))
	var pitch := -rad_to_deg(atan2(dir.y, flat))
	return Vector2(clampf(yaw, -limits.x, limits.x), clampf(pitch, -limits.y, limits.y))


## Rotation d'une partie (penche, tourne, incline en degrés) dans le repère du personnage.
static func part_basis(angles: Vector3) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(angles.y)) * Basis(Vector3.RIGHT, -deg_to_rad(angles.x)) \
		* Basis(Vector3.BACK, -deg_to_rad(angles.z))


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null or frame == null:
		return
	var k := 1.0 - exp(-RATE * delta)
	for part: String in PARTS:
		current[part] = (current.get(part, Vector3.ZERO) as Vector3).lerp(goal.get(part, Vector3.ZERO), k)
	shrug = lerpf(shrug, shrug_goal, k)
	_accent_t = minf(_accent_t + delta, ACCENT_S)
	var head_world := skeleton.global_transform * skeleton.get_bone_global_pose(_bones.tete).origin
	var wanted := Vector2.ZERO
	if look_target != Vector3.INF:
		wanted = look_angles(head_world, look_target, frame.global_transform.basis, look_limits)
	look = look.lerp(wanted, 1.0 - exp(-look_rate * delta))
	if not is_engaged():
		last_head_up = _head_up(skeleton)
		return
	var nod := _accent * sin(_accent_t / ACCENT_S * PI) if _accent_t < ACCENT_S else 0.0
	var to_skel := skeleton.global_transform.basis.orthonormalized().inverse() \
		* frame.global_transform.basis.orthonormalized()
	var looks := {"buste": Vector3.ZERO, "cou": Vector3(look.y * 0.4, look.x * 0.4, 0.0),
		"tete": Vector3(look.y * 0.6 + nod, look.x * 0.6, 0.0)}
	# Repères des parents pris avant toute retouche : chaque os tourne dans son propre repère
	# local, et les rotations s'additionnent le long de la chaîne buste → cou → tête.
	var turns: Array = []
	for part: String in PARTS:
		turns.append([int(_bones[part]), (current[part] as Vector3) + (looks[part] as Vector3)])
	if _shoulders.x >= 0 and _shoulders.y >= 0 and absf(shrug) > 0.05:
		turns.append([_shoulders.x, Vector3(0.0, 0.0, shrug)])
		turns.append([_shoulders.y, Vector3(0.0, 0.0, -shrug)])
	var parents: Array[Basis] = []
	for turn: Array in turns:
		var parent := skeleton.get_bone_parent(int(turn[0]))
		parents.append(skeleton.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis())
	for i in turns.size():
		_turn(skeleton, int(turns[i][0]), parents[i], to_skel, turns[i][1])
	last_head_up = _head_up(skeleton)


func _head_up(skeleton: Skeleton3D) -> Vector3:
	return (skeleton.global_transform.basis * skeleton.get_bone_global_pose(_bones.tete).basis.y).normalized()


## Tourne l'os [param bone] de [param angles] (repère du personnage) autour de son origine :
## rotation locale = P⁻¹ · R · P · L, où P est le repère de son parent dans le squelette.
static func local_turn(local: Quaternion, parent: Basis, to_skel: Basis, angles: Vector3) -> Quaternion:
	var rotation_skel := to_skel * part_basis(angles) * to_skel.inverse()
	var delta := parent.inverse() * rotation_skel * parent
	return (Quaternion(delta.orthonormalized()) * local).normalized()


func _turn(skeleton: Skeleton3D, bone: int, parent: Basis, to_skel: Basis, angles: Vector3) -> void:
	if angles.length_squared() < 0.0001:
		return
	skeleton.set_bone_pose_rotation(bone, local_turn(skeleton.get_bone_pose_rotation(bone), parent,
		to_skel, angles))
