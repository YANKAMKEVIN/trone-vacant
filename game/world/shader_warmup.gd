class_name ShaderWarmup
extends Node
## Prépare les shaders d'un lieu derrière un voile, avant que le joueur ne prenne la main.
##
## Bug S24 du 9 décembre : le téléphone compilait un shader la première fois qu'un matériau,
## un feu ou un rayon de lune entrait dans le champ, et l'image restait figée de 0,2 à 1,6 s.
## Ici, une caméra de préparation regarde la salle dans toutes les directions depuis quelques
## points de la nef : tout ce qui peut s'afficher est dessiné (et donc compilé) une fois pendant
## le chargement. Le cache de shaders de Godot garde ensuite le résultat d'une partie à l'autre.

signal finished

## Images dessinées par point de vue (la compilation bloque la première).
const FRAMES_PER_VIEW: int = 2
## Directions regardées depuis chaque point [D].
const DIRECTIONS: int = 8

var place: Place
var views: Array[Transform3D] = []
var _camera: Camera3D
var _veil: CanvasLayer


## Prépare [param target] ; rend le nœud, à ajouter à l'arbre.
static func create(target: Place) -> ShaderWarmup:
	var warmup := ShaderWarmup.new()
	warmup.name = "PreparationShaders"
	warmup.place = target
	warmup.views = viewpoints(target.layout)
	return warmup


## Points de vue qui couvrent la salle : trois points au centre de la nef (près du trône, au
## milieu, près de l'entrée), chacun regardant dans [constant DIRECTIONS] directions, un peu
## vers le bas pour voir le sol, les objets et les tentures à la fois.
static func viewpoints(layout: RoomLayout) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	var depth := layout.size.z
	for z in [-depth * 0.3, 0.0, depth * 0.3]:
		var eye := Vector3(0.0, 2.2, z)
		for i in DIRECTIONS:
			var yaw := TAU * i / DIRECTIONS
			var look := eye + Vector3(sin(yaw), -0.35, cos(yaw))
			out.append(Transform3D.IDENTITY.translated(eye).looking_at(look, Vector3.UP))
	return out


func _ready() -> void:
	_veil = CanvasLayer.new()
	_veil.name = "Voile"
	_veil.layer = 100
	var cover := ColorRect.new()
	cover.color = UiTokens.color("NUIT")
	cover.size = get_viewport().get_visible_rect().size
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.add_child(cover)
	add_child(_veil)
	_camera = Camera3D.new()
	_camera.name = "CameraPreparation"
	var follow := place.camera_rig.camera
	_camera.fov = follow.fov
	_camera.near = follow.near
	_camera.far = follow.far
	place.add_child(_camera)
	place.player.set_physics_process(false)
	_run.call_deferred()


func _run() -> void:
	_camera.make_current()
	for view in views:
		_camera.global_transform = view
		for i in FRAMES_PER_VIEW:
			await get_tree().process_frame
	place.camera_rig.camera.make_current()
	place.player.set_physics_process(true)
	_camera.queue_free()
	await _fade_out()
	finished.emit()
	queue_free()


func _fade_out() -> void:
	var cover := _veil.get_child(0) as ColorRect
	var tween := create_tween()
	tween.tween_property(cover, "modulate:a", 0.0, UiTokens.duration("panneau_max"))
	await tween.finished
	_veil.queue_free()
