class_name TitleBackdrop2D
extends Control
## Le fond de l'écran titre du Trône vacant 2D : une peinture de l'appli (`data/deux_d/titre.json`,
## « image ») qui avance très lentement en aller et retour, assombrie pour que le titre et les
## cartes se lisent [D]. Remplace la salle du trône en 3D de [TitleBackdrop].

const DATA_PATH: String = "res://data/deux_d/titre.json"

var image: TextureRect
var _tween: Tween


static func create() -> TitleBackdrop2D:
	var b := TitleBackdrop2D.new()
	b.name = "DecorTitre2D"
	return b


static func data() -> Dictionary:
	return DataFile.load_dict(DATA_PATH)


func _ready() -> void:
	# set_anchors_preset seul laisse la taille à 0×0 (fond gris au titre, contrôle du 12/12).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var spec := data()
	image = TextureRect.new()
	image.name = "Peinture"
	image.texture = load(str(spec.get("image", ""))) as Texture2D
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.modulate = Color(str(spec.get("teinte", "#b8b0c8")))
	image.pivot_offset = get_viewport_rect().size * _vec2(spec.get("vise"), Vector2(0.5, 0.4))
	add_child(image)
	Audio.on_place(str(spec.get("musique", "salle_du_trone")))
	var zoom := float(spec.get("zoom", 1.08))
	var seconds := UiTokens.duration("titre_camera")
	_tween = create_tween().set_loops()
	_tween.tween_property(image, "scale", Vector2.ONE * zoom, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(image, "scale", Vector2.ONE, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


static func _vec2(raw: Variant, fallback: Vector2) -> Vector2:
	if raw is Array and (raw as Array).size() == 2:
		return Vector2(float(raw[0]), float(raw[1]))
	return fallback
