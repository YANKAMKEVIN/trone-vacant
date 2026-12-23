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

static var _data: Dictionary = {}

## Vrai tant que ses mots s'écrivent.
var talking: bool = false
var mesh: MeshInstance3D
## x : paupières, y : sourcils, z : colère, w : bouche ; et le sourire à part.
var now := Vector4.ZERO
var smile: float = 0.0
var _mood: Dictionary = {}
var _clock: float = 0.0
var _next_blink: float = 1.0
var _blink: float = -1.0
var _wait: int = 0
var _near: bool = false
var _rng := RandomNumberGenerator.new()


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Anime le visage de [param model] (scène du fichier [param path]) ; null s'il n'a pas de visage HD repéré.
static func attach(model: Node, path: String) -> FaceLife:
	var marks: Dictionary = (data().visages as Dictionary).get(
		path.get_file().get_basename().trim_suffix(ModelVariants.HIGH_SUFFIX), {})
	var face := model.find_child(SkinLook.FACE_NODE, true, false) as MeshInstance3D
	if marks.is_empty() or face == null:
		return null
	var material := face.get_surface_override_material(0) as ShaderMaterial
	if material == null:
		return null
	material.set_shader_parameter("visage_vivant", 1.0)
	material.set_shader_parameter("oeil_g", _vec(marks.oeil_g))
	material.set_shader_parameter("oeil_d", _vec(marks.oeil_d))
	material.set_shader_parameter("bouche", _vec(marks.bouche))
	material.set_shader_parameter("sourcils_v", Vector2(marks.sourcils[0], marks.sourcils[1]))
	var life := FaceLife.new()
	life.name = NODE_NAME
	life.mesh = face
	life._rng.seed = hash(path) + face.get_instance_id()
	life._next_blink = life._rng.randf_range(0.5, 4.0)
	face.add_child(life)
	return life


## Le visage vivant porté par [param frame] ou un de ses enfants ; null sans visage HD.
static func of(frame: Node) -> FaceLife:
	return frame.find_child(NODE_NAME, true, false) as FaceLife if frame != null else null


## Prend l'humeur [param mood] (`mise_en_scene.json`), à [param share] de sa force ; "" : visage au repos.
func feel(mood: String, share: float = 1.0) -> void:
	_mood = {}
	var found: Dictionary = (data().humeurs as Dictionary).get(mood, {})
	for key: String in found:
		_mood[key] = float(found[key]) * share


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
	now = Vector4.ZERO
	smile = 0.0
	_blink = -1.0
	mesh.set_instance_shader_parameter("mimique", now)
	mesh.set_instance_shader_parameter("sourire", smile)


func advance(delta: float) -> void:
	_clock += delta
	var ease_ := clampf(delta * EASE, 0.0, 1.0)
	var lids := maxf(float(_mood.get("paupieres", 0.0)), _blinking(delta))
	now.x = lids if lids > now.x else move_toward(now.x, lids, delta * 9.0)
	now.y = lerpf(now.y, float(_mood.get("sourcils", 0.0)), ease_)
	now.z = lerpf(now.z, float(_mood.get("colere", 0.0)), ease_)
	now.w = lerpf(now.w, _mouth(), clampf(delta * 22.0, 0.0, 1.0))
	smile = lerpf(smile, float(_mood.get("sourire", 0.0)), ease_)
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
