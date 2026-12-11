class_name KameModel
extends Node3D
## Le corps visible de Kamé : le modèle peint, rigué par Mixamo, et ses animations de
## déplacement mélangées par [Locomotion]. Le joueur lui donne sa vitesse au sol et sa vitesse
## de virage ([method animate]) ; le modèle ne décide de rien d'autre.
##
## Arbre d'animation : repos ─┐
##                     marche → seek_walk ─┐ run ─┘→ move → sortie
##                     course → seek_run ──┘
## Marche et course sont lues au temps exact de la phase commune (pas de glissement des pieds).

## Couche de rendu des personnages (en plus de la couche 1) : la lumière de personnage
## n'éclaire qu'elle.
const CHARACTER_LAYER: int = 2

var loco: Locomotion = Locomotion.load_default()
var phase: float = 0.0
var lean: float = 0.0
## Bascule avant / arrière (radians, autour de x) : poids du corps quand il accélère ou freine.
var pitch: float = 0.0
var _last_speed: float = 0.0
var model: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
var tree: AnimationTree
## Pieds droits en mouvement ([FootAligner]) ; null si désactivé dans les données.
var feet: FootAligner
var _pivot: Node3D
## Vrai si la charte des peaux habille ce corps ([SkinLook]).
var skinned: bool = false


func _ready() -> void:
	_pivot = Node3D.new()
	_pivot.name = "Inclinaison"
	add_child(_pivot)
	var scene: PackedScene = load(loco.data.get("model", ""))
	model = scene.instantiate()
	model.name = "Modele"
	model.rotation.y = deg_to_rad(float(loco.data.get("yaw_offset_deg", 0.0)))
	_pivot.add_child(model)
	player = model.find_children("*", "AnimationPlayer", true, false)[0]
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mesh.set_layer_mask_value(CHARACTER_LAYER, true)
	# Personnage du modèle (Kamé, ou Sika avec le modèle d'Alma) : nom du fichier.
	skinned = SkinLook.apply(model, str(loco.data.get("model", "")).get_file().get_basename()) > 0
	tree = _build_tree()
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	# Frère de l'AnimationPlayer : mêmes chemins de pistes (racine = le modèle).
	player.get_parent().add_child(tree)
	tree.anim_player = tree.get_path_to(player)
	feet = FootAligner.attach(skeleton, loco.data.get("pieds", {}))
	animate(0.0, 0.0, 0.0)


func _process(_delta: float) -> void:
	if skinned:
		SkinLook.sync_fog(get_viewport())


## Met à jour les poids, la phase des pas et l'inclinaison dans les virages.
## [param speed] : vitesse au sol (m/s) ; [param turn_rate] : vitesse de virage (rad/s).
func animate(speed: float, turn_rate: float, delta: float) -> void:
	phase = loco.advance_phase(phase, speed, delta)
	var weights := loco.weights(speed)
	var moving: float = 1.0 - weights.idle
	tree.set("parameters/move/blend_amount", moving)
	if feet != null:
		feet.influence = moving
	tree.set("parameters/run/blend_amount", loco.run_amount(speed))
	tree.set("parameters/seek_walk/seek_request", loco.clip_time("walk", phase))
	tree.set("parameters/seek_run/seek_request", loco.clip_time("run", phase))
	var lean_data: Dictionary = loco.data.get("lean", {})
	var max_lean := deg_to_rad(float(lean_data.get("max_deg", 0.0)))
	var goal := clampf(turn_rate * speed * float(lean_data.get("per_turn_speed", 0.0)),
		-max_lean, max_lean)
	lean = lerpf(lean, goal, clampf(float(lean_data.get("follow", 8.0)) * delta, 0.0, 1.0))
	_pivot.rotation.z = lean
	_weigh(speed, delta)


## Penche le corps vers l'avant quand il prend de la vitesse, vers l'arrière quand il freine
## (l'arrêt se reçoit sur un pas, le demi-tour se lit), selon `poids` dans les données.
func _weigh(speed: float, delta: float) -> void:
	if delta <= 0.0:
		return
	var weight: Dictionary = loco.data.get("poids", {})
	var accel := (speed - _last_speed) / delta
	_last_speed = speed
	var max_pitch := deg_to_rad(float(weight.get("max_deg", 0.0)))
	# Avant = vers −z : rotation négative autour de x.
	var goal := clampf(-accel * deg_to_rad(float(weight.get("par_acceleration_deg", 0.0))),
		-max_pitch, max_pitch)
	pitch = lerpf(pitch, goal, clampf(float(weight.get("suivi", 12.0)) * delta, 0.0, 1.0))
	_pivot.rotation.x = pitch


## Abaisse le corps de [param amount] mètres (se glisser sous une branche) : il se penche en
## arrière et descend un peu. Mouvement de remplacement tant que le clip Mixamo manque.
func crouch(amount: float) -> void:
	_pivot.position.y = -amount * 0.35
	_pivot.rotation.x = pitch + amount * 1.1


## Position du pied de référence dans le repère du modèle (pour les tests et les outils).
func foot_position() -> Vector3:
	var bone := skeleton.find_bone(str(loco.data.get("foot_bone", "")))
	return skeleton.global_transform * skeleton.get_bone_global_pose(bone).origin


func _build_tree() -> AnimationTree:
	var root := AnimationNodeBlendTree.new()
	var nodes := {
		"idle": _clip(loco.clips.idle), "walk": _clip(loco.clips.walk),
		"run_clip": _clip(loco.clips.run), "seek_walk": AnimationNodeTimeSeek.new(),
		"seek_run": AnimationNodeTimeSeek.new(), "run": AnimationNodeBlend2.new(),
		"move": AnimationNodeBlend2.new(),
	}
	for key: String in nodes:
		root.add_node(key, nodes[key])
	root.connect_node("seek_walk", 0, "walk")
	root.connect_node("seek_run", 0, "run_clip")
	root.connect_node("run", 0, "seek_walk")
	root.connect_node("run", 1, "seek_run")
	root.connect_node("move", 0, "idle")
	root.connect_node("move", 1, "run")
	root.connect_node("output", 0, "move")
	var result := AnimationTree.new()
	result.name = "Animations"
	result.tree_root = root
	return result


func _clip(clip_name: String) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip_name
	return node
