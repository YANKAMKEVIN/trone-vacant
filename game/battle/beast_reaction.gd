class_name BeastReaction
extends SkeletonModifier3D
## Corps des bêtes au combat : un coup les repousse dans son sens, tête et échine en retard ; à terre, elles
## basculent sur le flanc et n'en bougent plus. Avant, elles tremblaient sur place puis s'aplatissaient.
## Trois squelettes maison ([code]bete_[/code], [code]chaine_[/code], [code]aile_[/code]) ; réglages : section
## `betes` de `data/battle/ressenti.json`. La figure ne bouge pas : seul l'os racine se déplace.

const NODE_NAME: String = "ReactionBete"

var _figure: Node3D
var _model: CharacterModel
var _spec: Dictionary = {}
var _root: int = -1
## [os, part de la flexion].
var _spine: Array[Array] = []
var _push: Vector3 = Vector3.ZERO
var _shock: Dictionary = {}
var _clock: float = 0.0
var _rate: float = 1.0
var _scale: float = 1.0
## Avancée de la chute (s) ; négative : debout.
var fall: float = -1.0
## Côté où elle tombe : +1 ou -1 autour de son axe avant.
var _side: float = 1.0
var _middle: float = 0.0
var _girth: float = 0.0


## La couche de [param figure], posée au premier appel ; null si ce n'est pas une bête connue.
static func of(figure: Node3D) -> BeastReaction:
	for child in figure.get_children():
		var model := child as CharacterModel
		if model == null or model.skeleton == null:
			continue
		var there := model.skeleton.get_node_or_null(NODE_NAME) as BeastReaction
		if there != null:
			return there
		var families: Dictionary = ReactionFeedback.data().betes.familles
		for prefix: String in families:
			# Un seul os : un mannequin, un poteau ou un treuil, pas une bête.
			if model.skeleton.get_bone_count() > 1 and model.skeleton.get_bone_name(0).begins_with(prefix):
				return _attach(figure, model, families[prefix])
	return null


static func _attach(figure: Node3D, model: CharacterModel, spec: Dictionary) -> BeastReaction:
	var node := BeastReaction.new()
	node.name = NODE_NAME
	node._figure = figure
	node._model = model
	node._spec = spec
	node._root = 0
	var sk := model.skeleton
	for part: Array in spec.echine:
		var bone := sk.find_bone(str(part[0]))
		if bone >= 0:
			node._spine.append([bone, float(part[1])])
	node._girth = model.height() * float(spec.epaisseur)
	node.active = false
	sk.add_child(node)
	return node


## Un coup venu de [param source] (point du monde, infini si inconnu).
func hit(source: Vector3, strong: bool, rate: float, reduced: bool) -> void:
	if fall >= 0.0:
		return
	_shock = ReactionFeedback.data().betes.critique if strong else ReactionFeedback.data().betes.coup
	_push = ImpactResponse.away(_figure.global_position, source, _figure.global_basis)
	_scale = float(ReactionFeedback.data().corps.mouvements_reduits) if reduced else 1.0
	_rate = maxf(rate, 0.01)
	_clock = 0.0
	active = true


## Tombe du côté opposé au dernier coup, et y reste.
func drop(rate: float) -> void:
	if fall >= 0.0:
		return
	var side := _figure.global_basis.x.dot(_push)
	_side = -1.0 if side > 0.0 else 1.0
	_rate = maxf(rate, 0.01)
	# Hauteur du centre à cet instant (m) : un oiseau tombe de là où il vole.
	var sk := _model.skeleton
	var centre := sk.global_transform * sk.get_bone_global_pose(maxi(sk.find_bone(str(_spec.centre)), 0)).origin
	_middle = maxf(centre.y - _figure.global_position.y, 0.0)
	fall = 0.0
	active = true
	if _model.player != null:
		_model.player.pause()


func stand() -> void:
	fall = -1.0
	active = false
	_model.play("idle")


## Part de la chute accomplie à [param t] (0 à 1) : lente à partir, brutale au sol, un petit rebond.
static func tumble(t: float) -> float:
	if t < 0.7:
		return pow(t / 0.7, 2.2)
	var k := clampf((t - 0.7) / 0.3, 0.0, 1.0)
	return 1.0 - 0.09 * sin(k * PI) * (1.0 - k)


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	_clock += delta * _rate
	var shock := 0.0
	if not _shock.is_empty() and _clock < ImpactResponse.duration(_shock):
		shock = ImpactResponse.envelope(_clock, _shock) * _scale
	elif fall < 0.0:
		active = false
		return
	var to_bones := sk.global_basis.inverse()
	if absf(shock) > 0.0001:
		_recoil(sk, to_bones, shock)
	if fall >= 0.0:
		fall += delta * _rate
		_lie(sk, to_bones, tumble(clampf(fall / float(_spec.chute_s), 0.0, 1.0)))


func _recoil(sk: Skeleton3D, to_bones: Basis, shock: float) -> void:
	var body := sk.get_bone_global_pose(_root)
	body.origin += to_bones * (_push * float(_shock.recul_m) * _model.height() * shock)
	sk.set_bone_global_pose(_root, body)
	var axis := (to_bones * Vector3.UP.cross(_push)).normalized()
	for part in _spine:
		var pose := sk.get_bone_global_pose(part[0])
		pose.basis = Basis(axis, deg_to_rad(float(_shock.flexion_deg)) * float(part[1]) * shock) * pose.basis
		sk.set_bone_global_pose(part[0], pose)


## Bascule autour de l'axe avant de la bête, son centre descendu à la moitié de son épaisseur.
func _lie(sk: Skeleton3D, to_bones: Basis, done: float) -> void:
	var axis := (to_bones * _figure.global_basis.z).normalized()
	var centre := sk.to_local(_figure.global_position + Vector3.UP * _middle)
	var turn := Basis(axis, deg_to_rad(float(_spec.bascule_deg)) * _side * done)
	var body := sk.get_bone_global_pose(_root)
	body.origin = centre + turn * (body.origin - centre) \
		- to_bones * (Vector3.UP * maxf(_middle - _girth, 0.0) * done)
	body.basis = turn * body.basis
	sk.set_bone_global_pose(_root, body)
	# La tête et les pattes se relâchent.
	for part: Array in _spec.relache:
		var bone := sk.find_bone(str(part[0]))
		if bone >= 0:
			sk.set_bone_pose_rotation(bone, sk.get_bone_pose_rotation(bone)
				* Quaternion.from_euler(Vector3(part[1], part[2], part[3]) * (PI / 180.0) * done))
