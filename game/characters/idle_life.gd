class_name IdleLife
extends SkeletonModifier3D
## Vie du corps à l'arrêt : par-dessus le clip de repos (ou de parole) d'un humain Mixamo, la poitrine
## se soulève au souffle, la tête flotte un peu, le poids passe d'une jambe à l'autre. Les clips
## Mixamo de repos sont quasi immobiles ; sans cette couche, les personnages ont l'air figés.
## Réglages : `data/personnages/repos_vivant.json`. Les rotations sont appliquées dans l'espace du
## squelette (indépendamment des axes de chaque os) ; coût : quatre os par image, seulement au repos.
## Les bêtes (squelette maison, sans os `mixamorig`) n'en ont pas.

const PATH: String = "res://data/personnages/repos_vivant.json"
const PREFIX: String = "mixamorig_"

static var _data: Dictionary = {}

## Force actuelle (0 : rien, 1 : pleine), lissée vers [member target].
var weight: float = 0.0
var target: float = 0.0
var fade: float = 0.4
## Lecteur dont le clip courant décide de la force (repos et parole : 1 ; le reste : 0).
var player: AnimationPlayer
var clip_names: Array[String] = []
## Force imposée de l'extérieur (Kamé, dont le corps passe par un arbre d'animation) ; négative :
## la force vient du clip joué par [member player].
var external: float = -1.0
var phase: float = 0.0
var spec: Dictionary = {}
## Dernier angle de souffle appliqué à la poitrine (radians) : pour les tests.
var last_breath: float = 0.0

var _bones: Dictionary = {}
var _clock: float = 0.0


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Pose la couche sous [param skeleton] pour le personnage [param id] ; rend null sans os Mixamo,
## sans lecteur ou si les données la coupent. [param entry] est l'entrée de `modeles.json`.
static func attach(skeleton: Skeleton3D, player: AnimationPlayer, id: String, entry: Dictionary) -> IdleLife:
	var all := data()
	if skeleton == null or player == null or not bool(all.get("actif", true)):
		return null
	if not bool(entry.get("repos_vivant", true)):
		return null
	var life := IdleLife.new()
	life.name = "ReposVivant"
	life.spec = all
	life.fade = float(all.get("fondu", 0.4))
	life.player = player
	var usages: Dictionary = entry.get("clips", {})
	for usage: Variant in all.get("clips", ["idle"]):
		var clip := String(usages.get(String(usage), ""))
		if clip != "":
			life.clip_names.append(clip)
	life.phase = float(id.hash() % 1000) / 1000.0 * TAU
	for key: String in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"]:
		var bone := skeleton.find_bone(PREFIX + key)
		if bone < 0:
			life.free()
			return null
		life._bones[key] = bone
	skeleton.add_child(life)
	return life


## Rotation de l'os [param bone] de [param angle] radians autour de l'axe [param axis] du
## squelette : le décalage est exprimé dans l'espace du parent, quelle que soit l'orientation de l'os.
func _twist(skeleton: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
	if absf(angle) < 1e-6:
		return
	var parent := skeleton.get_bone_parent(bone)
	var parent_basis := skeleton.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis()
	var offset := parent_basis.inverse() * Basis(axis, angle) * parent_basis
	var local := Basis(skeleton.get_bone_pose_rotation(bone))
	skeleton.set_bone_pose_rotation(bone, (offset * local).get_rotation_quaternion())


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null or player == null:
		return
	if external >= 0.0:
		target = external
	else:
		target = 1.0 if player.is_playing() and clip_names.has(String(player.current_animation)) else 0.0
	weight = move_toward(weight, target, delta / maxf(fade, 0.01))
	_clock += delta
	if weight <= 0.0:
		last_breath = 0.0
		return
	var breath: Dictionary = spec.get("souffle", {})
	var head: Dictionary = spec.get("tete", {})
	var lean: Dictionary = spec.get("appui", {})
	var t := _clock + phase
	var inhale := sin(TAU * t / float(breath.get("periode", 3.9)))
	var w := weight
	var chest := deg_to_rad(float(breath.get("poitrine_deg", 0.9))) * inhale * w
	var shoulders := deg_to_rad(float(breath.get("epaules_deg", 0.5))) * inhale * w
	var counter := deg_to_rad(float(breath.get("tete_contre_deg", 0.5))) * inhale * w
	last_breath = chest
	var yaw := deg_to_rad(float(head.get("lacet_deg", 2.2))) * w * \
		(0.65 * sin(TAU * t / float(head.get("periode_lacet", 7.3))) + 0.35 * sin(TAU * t / 3.1 + 1.7))
	var pitch := deg_to_rad(float(head.get("tangage_deg", 0.9))) * w * sin(TAU * t / float(head.get("periode_tangage", 11.1)))
	var roll := deg_to_rad(float(lean.get("roulis_deg", 0.7))) * w * sin(TAU * t / float(lean.get("periode", 9.4)))
	# Axes du squelette : X latéral (tangage), Y vertical (lacet), Z de face (roulis).
	_twist(skeleton, _bones["Spine"], Vector3.FORWARD, roll)
	_twist(skeleton, _bones["Spine1"], Vector3.RIGHT, -chest * 0.5)
	_twist(skeleton, _bones["Spine2"], Vector3.RIGHT, -chest)
	_twist(skeleton, _bones["Spine2"], Vector3.RIGHT, -shoulders)
	_twist(skeleton, _bones["Neck"], Vector3.UP, yaw * 0.4)
	_twist(skeleton, _bones["Head"], Vector3.UP, yaw * 0.6)
	_twist(skeleton, _bones["Head"], Vector3.RIGHT, pitch + counter)
