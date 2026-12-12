class_name Figure2D
extends Node2D
## Un personnage peint du jeu 2D (`data/deux_d/figures.json`) : planche 4 directions × 4 images,
## origine aux pieds, taille réelle mise à l'échelle de la carte. Sans planche : silhouette
## neutre (validation technique seulement, règle 10).

const DATA: String = "res://data/deux_d/figures.json"
const ROWS: Dictionary = {"bas": 0, "gauche": 1, "droite": 2, "haut": 3}
## Hauteur par défaut d'un personnage sans fiche, en mètres [D].
const DEFAULT_HEIGHT_M: float = 1.6

var who: String = ""
## Direction regardée : bas, gauche, droite, haut.
var facing: String = "bas"
var walking: bool = false
var height_px: float = 160.0
var sprite: Sprite2D
var _clock: float = 0.0
var _fps: float = 8.0

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA)
	return _data


static func entry(figure: String) -> Dictionary:
	return (data().get("figures", {}) as Dictionary).get(figure, {})


## Vrai si [param figure] a sa planche peinte.
static func has_art(figure: String) -> bool:
	var path := str(entry(figure).get("planche", ""))
	return not path.is_empty() and ResourceLoader.exists(path)


## Taille réelle (m) : celle de la planche, sinon celle du modèle 3D (`data/personnages/modeles.json`).
static func height_m(figure: String) -> float:
	var own: Variant = entry(figure).get("hauteur_m", null)
	if own != null:
		return float(own)
	return float(CharacterModel.entry_of(figure).get("taille", DEFAULT_HEIGHT_M))


## Personnage [param figure] à l'échelle verticale [param px_per_m] de la carte.
static func create(figure: String, px_per_m: float) -> Figure2D:
	var node := Figure2D.new()
	node.who = figure
	node.name = "Figure_" + figure
	node.height_px = height_m(figure) * px_per_m
	node._fps = float(data().get("images_par_seconde", 8.0))
	return node


func _ready() -> void:
	if has_art(who):
		sprite = Sprite2D.new()
		sprite.name = "Planche"
		sprite.texture = load(str(entry(who).planche)) as Texture2D
		sprite.hframes = 4
		sprite.vframes = 4
		sprite.centered = false
		var frame_size := sprite.texture.get_size() / 4.0
		var ratio := height_px / frame_size.y
		sprite.scale = Vector2(ratio, ratio)
		sprite.offset = Vector2(-frame_size.x / 2.0, -frame_size.y)
		add_child(sprite)
	_show_frame()


## Regarde vers [param direction] (px écran) ; marche si [param moving].
func set_motion(direction: Vector2, moving: bool) -> void:
	if direction.length() > 0.01:
		facing = direction_name(direction)
	if walking != moving:
		walking = moving
		_clock = 0.0
	_show_frame()


static func direction_name(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "droite" if direction.x > 0.0 else "gauche"
	return "bas" if direction.y > 0.0 else "haut"


## Orientation du récit (radians, 0 = haut de l'écran) → direction de la planche.
static func yaw_name(yaw: float) -> String:
	return direction_name(Vector2(-sin(yaw), -cos(yaw)))


func column() -> int:
	return int(_clock * _fps) % 4 if walking else 0


func _process(delta: float) -> void:
	if walking:
		_clock += delta
		_show_frame()


func _show_frame() -> void:
	if sprite != null:
		sprite.frame = int(ROWS.get(facing, 0)) * 4 + column()
	else:
		queue_redraw()


func _draw() -> void:
	if sprite != null:
		return
	# Silhouette neutre : ombre et volume, sans faux dessin.
	var w := height_px * 0.32
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, w * 0.7, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(-w / 2.0, -height_px, w, height_px * 0.8), Color("3a4a7a"))
	draw_circle(Vector2(0, -height_px * 0.85), w * 0.45, Color("4a5a8a"))
