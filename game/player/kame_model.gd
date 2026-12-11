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
var model: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
var tree: AnimationTree
var _pivot: Node3D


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
	CombatClips.attach(player, skeleton)
	tree = _build_tree()
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	# Frère de l'AnimationPlayer : mêmes chemins de pistes (racine = le modèle).
	player.get_parent().add_child(tree)
	tree.anim_player = tree.get_path_to(player)
	animate(0.0, 0.0, 0.0)


## Met à jour les poids, la phase des pas et l'inclinaison dans les virages.
## [param speed] : vitesse au sol (m/s) ; [param turn_rate] : vitesse de virage (rad/s).
func animate(speed: float, turn_rate: float, delta: float) -> void:
	phase = loco.advance_phase(phase, speed, delta)
	var weights := loco.weights(speed)
	var moving: float = 1.0 - weights.idle
	tree.set("parameters/move/blend_amount", moving)
	tree.set("parameters/run/blend_amount", loco.run_amount(speed))
	tree.set("parameters/seek_walk/seek_request", loco.clip_time("walk", phase))
	tree.set("parameters/seek_run/seek_request", loco.clip_time("run", phase))
	var lean_data: Dictionary = loco.data.get("lean", {})
	var max_lean := deg_to_rad(float(lean_data.get("max_deg", 0.0)))
	var goal := clampf(turn_rate * speed * float(lean_data.get("per_turn_speed", 0.0)),
		-max_lean, max_lean)
	lean = lerpf(lean, goal, clampf(float(lean_data.get("follow", 8.0)) * delta, 0.0, 1.0))
	_pivot.rotation.z = lean


## Joue une fois le geste de combat [param usage] (« frappe_lance »…) ; rend sa durée en
## secondes, ou 0 si la bibliothèque de combat ne l'a pas (le geste garde son seul élan).
func play_combat(usage: String, _rate: float = 1.0) -> float:
	var clip := CombatClips.LIBRARY + "/" + CombatClips.clip_of(usage)
	if tree == null or CombatClips.clip_of(usage).is_empty() or not player.has_animation(clip):
		return 0.0
	((tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip") as AnimationNodeAnimation).animation = clip
	tree.set("parameters/combat/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	return player.get_animation(clip).length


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
	# Geste de combat joué une fois par-dessus le déplacement (lot A2, [CombatClips]).
	root.add_node("combat_clip", _clip(""))
	var shot := AnimationNodeOneShot.new()
	shot.fadein_time = 0.08
	shot.fadeout_time = 0.18
	root.add_node("combat", shot)
	root.connect_node("combat", 0, "move")
	root.connect_node("combat", 1, "combat_clip")
	root.connect_node("output", 0, "combat")
	var result := AnimationTree.new()
	result.name = "Animations"
	result.tree_root = root
	return result


func _clip(clip_name: String) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip_name
	return node
