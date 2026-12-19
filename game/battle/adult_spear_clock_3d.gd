class_name AdultSpearClock3D
extends Node
## Horloge locale du vrai AnimationTree. Restaurée à la fin ou si une chute remplace le clip.
signal finished
var model: KameModel
var clip: String
var rate := 1.0
var elapsed := 0.0
var duration := 0.0
var done := false
var _original_mode: int

static func start(figure: Node3D,body: KameModel,value: String,speed: float) -> AdultSpearClock3D:
	var previous:=figure.get_node_or_null("GesteAdulte") as AdultSpearClock3D
	if previous!=null:
		previous.stop(true)
		figure.remove_child(previous)
		previous.queue_free()
	var node:=AdultSpearClock3D.new()
	node.name="GesteAdulte"
	node.model=body
	node.clip=value
	node.rate=speed
	node.duration=body.player.get_animation(value).length+.12
	figure.add_child(node)
	node._original_mode=body.tree.callback_mode_process
	body.tree.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var root:=body.tree.tree_root as AnimationNodeBlendTree
	(root.get_node("combat_clip") as AnimationNodeAnimation).animation=value
	var shot:=root.get_node("combat") as AnimationNodeOneShot
	shot.fadein_time=.05
	shot.fadeout_time=.12
	body.tree.set("parameters/combat_rate/scale",1.0)
	body.tree.set("parameters/combat/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	body.tree.advance(0)
	return node

func _process(delta: float) -> void:
	if done: return
	if not is_instance_valid(model) or not is_instance_valid(model.tree):
		stop(true)
		return
	var current:=((model.tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip") as AnimationNodeAnimation).animation
	if current!=clip:
		stop(true)
		return
	var step:=minf(delta*rate,duration-elapsed)
	elapsed+=step
	model.tree.advance(step)
	model.skeleton.force_update_all_bone_transforms()
	if elapsed>=duration: stop(false)

func stop(preserve: bool) -> void:
	if done: return
	done=true
	set_process(false)
	if is_instance_valid(model) and is_instance_valid(model.tree):
		if not preserve:
			model.tree.set("parameters/combat/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
			model.tree.advance(0)
		model.tree.callback_mode_process=_original_mode
	finished.emit()
	queue_free()

func _exit_tree() -> void:
	stop(true)
