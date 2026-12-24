class_name LakeVision
extends Node
## Le rêve déjà écrit du chapitre 5 : monde 3D isolé, sans révéler le nom de la silhouette.
## Le texte original reste dans l'historique et sert de repli aux mouvements réduits et à la 2D.

signal finished
const DURATION := 12.6
const BEATS := [0.0, 4.0, 7.0, 9.5, DURATION]
var beat: int = 0
var view: SubViewport
var world: Node3D
var camera: Camera3D
var set_: Dictionary
var canvas: CanvasLayer
var cover: ColorRect
var whisper: Label
var time: float = 0.0
var parent_place: Place
var old_process_mode: int = Node.PROCESS_MODE_INHERIT
var parent_view: Viewport
var old_disabled: bool = false
var restored: bool = false


static func play(d: StoryDirector, key: String) -> bool:
	if key != "lac_du_lien" or not d.host.casts_3d() or not d.place.shots_enabled \
			or Settings.values.switch("mouvements_reduits"):
		return false
	var vision := LakeVision.new()
	vision.name = "VisionDuLac"
	vision.parent_place = d.place
	vision.old_process_mode = d.place.process_mode
	vision.parent_view = d.place.get_viewport()
	vision.old_disabled = vision.parent_view.disable_3d
	d.get_tree().root.add_child(vision)
	vision.build(d.host.state.flags)
	await vision.finished
	return true


func build(flags: Dictionary) -> void:
	canvas = CanvasLayer.new()
	canvas.layer = 80
	add_child(canvas)
	var frame := SubViewportContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.stretch = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(frame)
	view = SubViewport.new()
	view.own_world_3d = true
	view.size = Vector2i(parent_view.get_visible_rect().size)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_2X if Graphics.tier != "bas" else Viewport.MSAA_DISABLED
	frame.add_child(view)
	world = Node3D.new()
	view.add_child(world)
	set_ = LakeVisionSet.build(world, flags)
	camera = Camera3D.new()
	camera.near = 0.03
	camera.far = 250
	world.add_child(camera)
	camera.make_current()
	cover = ColorRect.new()
	cover.color = Color.BLACK
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(cover)
	whisper = UiStyle.label(I18n.t("Un nom qu’il a oublié."), "texte", "dialogue")
	whisper.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	whisper.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	whisper.offset_top = -95
	whisper.offset_bottom = -45
	whisper.modulate.a = 0
	whisper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(whisper)
	parent_view.disable_3d = true
	# Les correcteurs de peau du village ne doivent pas réimposer leur brouillard
	# et leur éclairage global au monde privé du rêve.
	if is_instance_valid(parent_place): parent_place.process_mode = Node.PROCESS_MODE_DISABLED
	Audio.set_duck("dialogue", true)
	seek(0)


func _process(delta: float) -> void:
	if view == null:
		return
	time = minf(time + delta, DURATION)
	seek(time)
	if time >= DURATION:
		end()


## Horloge pilotable pour une revue native reproductible ; cadence normale en jeu.
func seek(at: float) -> void:
	time = clampf(at, 0, DURATION)
	beat = 0 if time < 4.0 else (1 if time < 7.0 else (2 if time < 9.5 else 3))
	var walking := time < 5.6
	var z := lerpf(1.8, -0.8, smoothstep(0, 5.6, time))
	var yaw := deg_to_rad(155.0) * smoothstep(5.6, 8.2, time)
	for key: String in ["figure", "mirror"]:
		var model := set_[key] as CharacterModel
		model.position = Vector3(0, 0.01 if key == "figure" else -0.06, z)
		model.rotation.y = yaw
		model.play("walk" if walking else "idle")
		model.player.speed_scale = maxf(0.15, 0.9 * (1.0 - pow((time / 5.6) * 2.0 - 1.0, 2))) if walking else 1.0
	(set_.water as ShaderMaterial).set_shader_parameter("vision_temps", time)
	if time < 4.0:
		camera.position = Vector3(3.2, 1.8, 5.5).lerp(Vector3(2.5, 1.6, 4.8), smoothstep(0, 4, time))
		camera.look_at(Vector3(0, 1.0, z - 0.8))
		camera.fov = 43
	elif time < 7.0:
		camera.position = Vector3(2.0, 1.5, 0.5).lerp(Vector3(1.65, 1.5, 0.1), smoothstep(4, 7, time))
		camera.look_at(Vector3(0, 1.15, z))
		camera.fov = 40
	elif time < 9.5:
		var key: Node3D = set_.key
		var front := -(set_.figure as CharacterModel).global_basis.z
		var aim := key.global_position
		camera.global_position = aim + front * 0.43 + Vector3(0.12, 0.04, 0)
		if camera.global_position.distance_to(aim) > 0.01: camera.look_at(aim)
		camera.fov = 34
	else:
		camera.position = Vector3(-0.9, 1.45, 1.1).lerp(Vector3(-0.75, 1.45, 0.9), smoothstep(9.5, 11.7, time))
		camera.look_at(Vector3(0, 1.3, z))
		camera.fov = 38
	var face := FaceLife.of(set_.figure)
	if face != null:
		face.feel("tendresse", 0.45)
		face.talking = time >= 9.6 and time < 11.6
		face.look(camera.global_position if time >= 9.5 else Vector3.INF)
	cover.modulate.a = 1.0 - smoothstep(0, 0.75, time) if time < 1.0 else smoothstep(11.7, DURATION, time)
	whisper.modulate.a = smoothstep(9.6, 10.4, time) * (1.0 - smoothstep(11.6, DURATION, time))


func _unhandled_input(event: InputEvent) -> void:
	var tap := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	tap = tap or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
	if tap or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		end()


func end() -> void:
	if restored: return
	set_process(false)
	world.process_mode = Node.PROCESS_MODE_DISABLED
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	canvas.visible = false
	_restore()
	finished.emit()
	_dispose.call_deferred()


func _dispose() -> void:
	# Laisser finir la mise à jour des instances avant de détruire leurs matériaux et leur monde.
	await get_tree().process_frame
	queue_free()


func _restore() -> void:
	if restored: return
	restored = true
	if is_instance_valid(parent_view): parent_view.disable_3d = old_disabled
	if is_instance_valid(parent_place): parent_place.process_mode = old_process_mode
	Audio.set_duck("dialogue", false)


func _exit_tree() -> void:
	_restore()
