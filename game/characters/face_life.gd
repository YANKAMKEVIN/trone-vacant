class_name FaceLife
extends Node
## Visage vivant d'un personnage à visage HD (nœud « Visage ») : il cligne des yeux, sa bouche s'ouvre
## quand il parle, ses sourcils et ses lèvres disent son humeur. Rien n'est ajouté au modèle : la peinture
## glisse dans `face_warp.gdshaderinc`. Repères et humeurs : `data/personnages/mimiques.json`.

const PATH: String = "res://data/personnages/mimiques.json"
const NODE_NAME: String = "Mimique"
## Vitesse des expressions (part du chemin par seconde) [D].
const EASE: float = 7.0
## Images entre deux coups d'œil à la distance de la caméra.
const LOOK: int = 12

## Un œil hors du visage : la peinture n'en a pas de lisible, rien n'y bouge.
const NOWHERE: Array = [9.0, 9.01, 9.0, 0.001]

static var _data: Dictionary = {}

## Vrai tant que ses mots s'écrivent.
var talking: bool = false
## Fermeture tenue par un tableau (0 : clignements libres, 1 : yeux fermés).
var closed_lids: float = 0.0
var mesh: MeshInstance3D
var skeleton: Skeleton3D
## Point regardé (monde) ; [constant Vector3.INF] : personne, les yeux vivent seuls.
var target: Vector3 = Vector3.INF
## Vrai pour un corps sans visage HD : ses repères sont en mètres autour de l'os de la tête.
var projected: bool = false
var gaze := Vector2.ZERO
var _head: int = -1
var _dart := Vector2.ZERO
var _next_dart: float = 0.0
## x : paupières, y : sourcils, z : colère, w : bouche ; et le sourire à part.
var now := Vector4.ZERO
var smile: float = 0.0
## Correction du repos peint de ce visage seulement ; les humeurs restent expressives.
var smile_rest: float = 0.0
var _mood: Dictionary = {}
var _clock: float = 0.0
var _next_blink: float = 1.0
var _blink: float = -1.0
var _wait: int = 0
var _near: bool = false
var _rng := RandomNumberGenerator.new()
var _posed_space := Transform3D.IDENTITY
var _posed_space_valid := false
var _lids := preload("res://game/characters/face_lid_holds.gd").new()


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Anime le visage de [param model] (scène du fichier [param path]) ; null s'il n'a pas de visage HD repéré.
static func attach(model: Node, path: String) -> FaceLife:
	var marks: Dictionary = (data().visages as Dictionary).get(
		path.get_file().get_basename().trim_suffix(ModelVariants.HIGH_SUFFIX), {})
	if marks.is_empty():
		return null
	var flat := bool(marks.get("projete", false))
	var face := _body_of(model) if flat else model.find_child(SkinLook.FACE_NODE, true, false) as MeshInstance3D
	if face == null:
		return null
	var material := face.get_surface_override_material(0) as ShaderMaterial
	if material == null:
		return null
	material.set_shader_parameter("visage_vivant", 2.0 if flat else 1.0)
	material.set_shader_parameter("oeil_g", _vec(marks.get("oeil_g", NOWHERE)))
	material.set_shader_parameter("oeil_d", _vec(marks.get("oeil_d", NOWHERE)))
	material.set_shader_parameter("bouche", _vec(marks.bouche))
	if marks.has("paupiere"):
		material.set_shader_parameter("paupiere_peau", Color(str(marks.paupiere)))
	var brows: Array = marks.get("sourcils", [8.0, 8.0])
	material.set_shader_parameter("sourcils_v", Vector2(brows[0], brows[1]))
	var life := FaceLife.new()
	life.name = NODE_NAME
	life.smile_rest = clampf(float(marks.get("repos_sourire", 0.0)), -0.6, 0.6)
	life.mesh = face
	life.projected = flat
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		life.skeleton = skeletons[0]
		life._head = DialoguePose.bone_of(life.skeleton, "Head")
	if flat and life._head < 0:
		life.free()
		return null
	if life._head >= 0:
		# Même repère réellement joué pour les iris HD et pour la peinture projetée.
		life.skeleton.skeleton_updated.connect(life._follow_head)
	life._rng.seed = hash(path) + face.get_instance_id()
	life._next_blink = life._rng.randf_range(0.5, 4.0)
	face.add_child(life)
	return life


## Chaque prise rend sa propre fermeture ; l’ordre de destruction ne doit pas rouvrir un autre tableau.
func claim_lids(owner: Object) -> float:
	return _lids.claim(owner,closed_lids)

func hold_lids(value: float, owner: Object) -> void:
	closed_lids=_lids.hold(value,owner,closed_lids)

func release_lids(owner: Object) -> void:
	closed_lids=_lids.release(owner,closed_lids)


## Le visage vivant porté par [param frame] ou un de ses enfants ; null sans visage HD.
static func of(frame: Node) -> FaceLife:
	return frame.find_child(NODE_NAME, true, false) as FaceLife if frame != null else null


## Le maillage qui porte la tête d'un corps d'un seul tenant : le plus fourni.
static func _body_of(model: Node) -> MeshInstance3D:
	var best: MeshInstance3D = null
	for node: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if node.mesh != null and (best == null or node.mesh.get_faces().size() > best.mesh.get_faces().size()):
			best = node
	return best


## Du monde vers la tête au repos, l'os de la tête à l'origine.
func head_space() -> Transform3D:
	var rest := skeleton.get_bone_global_rest(_head)
	return Transform3D(rest.basis, Vector3.ZERO) \
		* (skeleton.global_transform * skeleton.get_bone_global_pose(_head)).affine_inverse()


func _follow_head() -> void:
	if not _near or not mesh.is_inside_tree():
		return
	_posed_space = head_space()
	_posed_space_valid = true
	if not projected: return
	# Depuis le maillage, pas depuis le monde : une ruée ne décale pas le visage d'une image.
	var t := _posed_space * mesh.global_transform
	for row in 3:
		var line := Vector4(t.basis.x[row], t.basis.y[row], t.basis.z[row], t.origin[row])
		mesh.set_instance_shader_parameter(["tete_x", "tete_y", "tete_z"][row], line)


## Regarde [param point] (monde) ; [constant Vector3.INF] : plus personne.
func look(point: Vector3) -> void:
	target = point


## Iris voulus pour un point en [param local] (repère de la tête, +z devant) : nul s'il est derrière.
static func gaze_to(local: Vector3) -> Vector2:
	var side := atan2(local.x, local.z)
	if absf(side) > 1.5:
		return Vector2.ZERO
	var up := atan2(local.y, Vector2(local.x, local.z).length())
	return Vector2(clampf(side / 0.8, -1.0, 1.0) * 0.4, -clampf(up / 0.6, -1.0, 1.0) * 0.32)


func _look(delta: float) -> void:
	_next_dart -= delta
	if _next_dart <= 0.0:
		_next_dart = _rng.randf_range(0.6, 2.4)
		# Face à quelqu'un, l'œil ne fait que frémir ; seul, il jette un regard de côté.
		var reach := 0.05 if target.is_finite() else 0.2
		_dart = Vector2(_rng.randf_range(-reach, reach), _rng.randf_range(-reach, reach) * 0.35)
	var goal := _dart
	if target.is_finite() and _head >= 0:
		var space := _posed_space if _posed_space_valid else head_space()
		goal += gaze_to(space * target - Vector3(0, 0.07, 0))
	gaze = gaze.lerp(goal, clampf(delta * 18.0, 0.0, 1.0))
	mesh.set_instance_shader_parameter("regard", gaze)


## Prend l'humeur [param mood] (`mise_en_scene.json`), à [param share] de sa force ; "" : visage au repos.
func feel(mood: String, share: float = 1.0) -> void:
	_mood = {}
	var found: Dictionary = (data().humeurs as Dictionary).get(mood, {})
	for key: String in found:
		_mood[key] = float(found[key]) * share


## Une transition de prise commence sur la douleur présente, sans anticiper le soulagement.
func feel_between(from: String, from_share: float, to: String, to_share: float, weight: float) -> void:
	var before: Dictionary = data().humeurs.get(from,{})
	var after: Dictionary = data().humeurs.get(to,{})
	_mood = {}
	var keys := before.keys()
	for key: String in after:
		if not key in keys: keys.append(key)
	for key: String in keys:
		_mood[key] = lerpf(float(before.get(key,0.))*from_share, float(after.get(key,0.))*to_share, clampf(weight,0.,1.))


func _process(delta: float) -> void:
	_wait -= 1
	if _wait < 0:
		_wait = LOOK
		var before := _near
		var camera := get_viewport().get_camera_3d()
		_near = camera != null and mesh.is_visible_in_tree() \
			and camera.global_position.distance_to(mesh.global_transform * mesh.get_aabb().get_center()) < float(data().portee_m)
		if before and not _near:
			rest()
	if _near:
		advance(delta)


## Visage de la peinture d'origine, yeux ouverts (il sort du champ : rien ne doit rester figé à mi-chemin).
func rest() -> void:
	_posed_space_valid = false
	now = Vector4(clampf(closed_lids, 0.0, 1.0), 0.0, 0.0, 0.0)
	smile = 0.0
	gaze = Vector2.ZERO
	mesh.set_instance_shader_parameter("regard", gaze)
	_blink = -1.0
	mesh.set_instance_shader_parameter("mimique", now)
	mesh.set_instance_shader_parameter("sourire", smile)


func advance(delta: float) -> void:
	closed_lids = _lids.read(closed_lids)
	_clock += delta
	_look(delta)
	var ease_ := clampf(delta * EASE, 0.0, 1.0)
	var lids := maxf(clampf(closed_lids, 0.0, 1.0), maxf(float(_mood.get("paupieres", 0.0)), _blinking(delta)))
	now.x = lids if lids > now.x else move_toward(now.x, lids, delta * 9.0)
	now.y = lerpf(now.y, float(_mood.get("sourcils", 0.0)), ease_)
	now.z = lerpf(now.z, float(_mood.get("colere", 0.0)), ease_)
	now.w = lerpf(now.w, _mouth(), clampf(delta * 22.0, 0.0, 1.0))
	smile = lerpf(smile, clampf(smile_rest + float(_mood.get("sourire", 0.0)), -1.0, 1.0), ease_)
	mesh.set_instance_shader_parameter("mimique", now)
	mesh.set_instance_shader_parameter("sourire", smile)


## Fermeture des paupières (0 à 1) d'un clignement en cours.
func _blinking(delta: float) -> float:
	var rule: Dictionary = data().clignement
	if _blink < 0.0:
		_next_blink -= delta
		if _next_blink > 0.0:
			return 0.0
		_blink = 0.0
		_next_blink = _rng.randf_range(rule.tous_les_s[0], rule.tous_les_s[1])
	_blink += delta / float(rule.duree_s)
	if _blink >= 1.0:
		_blink = -1.0
		return 0.0
	return clampf(sin(_blink * PI) * 1.35, 0.0, 1.0)


## Ouverture de la bouche : une syllabe après l'autre, jamais deux pareilles, avec de courts silences.
func _mouth() -> float:
	if not talking:
		return 0.0
	var beat := _clock / float(data().syllabes_s)
	var strength := fposmod(sin(floorf(beat) * 12.9898) * 43758.5453, 1.0)
	return float(data().ouverture) * sin(fposmod(beat, 1.0) * PI) * (0.0 if strength < 0.14 else 0.35 + 0.65 * strength)


static func _vec(a: Array) -> Vector4:
	return Vector4(a[0], a[1], a[2], a[3])
