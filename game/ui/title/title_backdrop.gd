class_name TitleBackdrop
extends Node3D
## Le monde derrière l'écran titre : la vraie salle du trône, la nuit, sans joueur, et une
## caméra qui avance très lentement vers le trône (`data/ui/titre.json`, « camera »), en
## aller et retour, et la mise en scène du titre ([TitleSet] : jumeaux, rayon de lune, braises).

const PLACE_ID: String = "salle_du_trone"

var layout: RoomLayout
var camera: Camera3D
var _tween: Tween


static func create() -> TitleBackdrop:
	var b := TitleBackdrop.new()
	b.name = "DecorTitre"
	b.layout = RoomLayout.load_place(PLACE_ID)
	return b


func _ready() -> void:
	RoomBuilder.build(layout, self)
	RoomLighting.build(layout, self)
	TitleSet.build(TitleModel.data().get("scene", {}), self)
	Audio.on_place(PLACE_ID)  # la musique de la salle dès l'écran titre [D]
	var spec: Dictionary = TitleModel.data().get("camera", {})
	camera = Camera3D.new()
	camera.name = "CameraTitre"
	camera.fov = float(spec.get("champ", 48.0))
	add_child(camera)
	camera.make_current()
	var from := _vec(spec.get("depart"), Vector3(0, 2.2, 11.5))
	var to := _vec(spec.get("arrivee"), Vector3(0, 2.6, 4.5))
	var look := _vec(spec.get("vise"), Vector3(0, 3.2, -8.0))
	_place_camera(from, look)
	var seconds := UiTokens.duration("titre_camera")
	_tween = create_tween().set_loops()
	_tween.tween_method(func(k: float) -> void: _place_camera(from.lerp(to, k), look), 0.0, 1.0, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_method(func(k: float) -> void: _place_camera(to.lerp(from, k), look), 0.0, 1.0, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _place_camera(at: Vector3, look: Vector3) -> void:
	camera.position = at
	camera.look_at(look, Vector3.UP)


static func _vec(raw: Variant, fallback: Vector3) -> Vector3:
	if raw is Array and (raw as Array).size() == 3:
		return Vector3(float(raw[0]), float(raw[1]), float(raw[2]))
	return fallback
