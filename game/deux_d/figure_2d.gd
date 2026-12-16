class_name Figure2D
extends Node2D
## Un personnage peint du jeu 2D (`data/deux_d/figures.json`) : planche 4 directions × N images
## (« colonnes », 4 par défaut, 8 pour un cycle de marche complet), origine aux pieds, taille réelle mise à l'échelle de la carte. Sans planche : silhouette
## neutre (validation technique seulement, règle 10).

const DATA: String = "res://data/deux_d/figures.json"
const ROWS: Dictionary = {"bas": 0, "gauche": 1, "droite": 2, "haut": 3}
## Hauteur par défaut d'un personnage sans fiche, en mètres [D].
const DEFAULT_HEIGHT_M: float = 1.6
## Longueur d'un pas en part de la taille [D], si la fiche ne donne pas « pas_m » (le pas dessiné) :
## la planche avance au rythme du sol parcouru (un demi-cycle par pas), pour que les pieds ne
## glissent pas, quelle que soit la vitesse.
const STEP_OF_HEIGHT: float = 0.33
## En courant, le pas s'allonge de ce facteur [D] (la planche n'a pas encore de course peinte).
const RUN_STRIDE: float = 1.3
## Rebond du corps à chaque pas, en part de la taille [D].
const BOB: float = 0.022
## Opacité de chacune des deux couches de l'ombre au sol [D].
const SHADOW_ALPHA: float = 0.2
## Tous les corps du lieu (éclairés par les flammes : [Reactions2D]).
const GROUP: StringName = &"figures_2d"

var who: String = ""
## Direction regardée : bas, gauche, droite, haut.
var facing: String = "bas"
var walking: bool = false
var height_px: float = 160.0
var sprite: Sprite2D
## Respiration et clignement (null pour un objet).
var life: BodyLife2D
var _clock: float = 0.0
var _fps: float = 8.0
## Pas faits depuis le départ (fraction comprise) ; avancé par [method advance].
var _steps: float = 0.0
var _driven: bool = false
var _cols: int = 4
var _step_m: float = 0.5

static var _data: Dictionary = {}
static var _gaps: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA)
	return _data


static func entry(figure: String) -> Dictionary:
	return (data().get("figures", {}) as Dictionary).get(figure, {})


## Agrandissement 2D d'une bête au combat (« echelle_combat », 1 sinon) : la taille des combattants
## sert aussi la 3D ; vue de côté, une bête basse et longue (varan) se lit trop petite [D].
static func combat_scale(figure: String) -> float:
	return float(entry(figure).get("echelle_combat", 1.0))


## Hauteur de vol (m) d'une bête ailée au combat 2D (« vol_m », 0 sinon) : elle plane, son ombre reste au sol [D].
static func flight_m(figure: String) -> float:
	return float(entry(figure).get("vol_m", 0.0))


## Vrai si [param figure] a sa planche peinte.
static func has_art(figure: String) -> bool:
	var path := str(entry(figure).get("planche", ""))
	return not path.is_empty() and ResourceLoader.exists(path)


## Vrai si [param figure] n'a pas encore de planche et reste cachée (`masquees` de `figures.json`)
## plutôt que dessinée en silhouette neutre.
static func is_masked(figure: String) -> bool:
	return figure in (data().get("masquees", []) as Array) and not has_art(figure)


## Taille réelle (m) : celle de la planche, sinon celle du modèle 3D (`data/personnages/modeles.json`).
static func height_m(figure: String) -> float:
	var own: Variant = entry(figure).get("hauteur_m", null)
	if own != null:
		return float(own)
	return float(CharacterModel.entry_of(figure).get("taille", DEFAULT_HEIGHT_M))


## Vide sous les pieds (px de la planche) dans une image de [param texture] découpée en
## [param vframes] rangées : les pieds peints ne touchent pas toujours le bas de la case, et le
## corps flotterait au-dessus de son ombre. Mesuré une fois par planche (première rangée).
static func foot_gap(texture: Texture2D, vframes: int) -> float:
	if texture == null:
		return 0.0
	var key := texture.resource_path + ":" + str(vframes)
	if _gaps.has(key):
		return _gaps[key]
	var img := texture.get_image()
	var gap := 0.0
	if img != null:
		if img.is_compressed():
			img.decompress()
		var fh := img.get_height() / maxi(vframes, 1)
		var used := img.get_region(Rect2i(0, 0, img.get_width(), fh)).get_used_rect()
		if used.size.y > 0:
			gap = float(fh - used.end.y)
	_gaps[key] = gap
	return gap


## Images par direction sur la planche de [param figure] (4 par défaut).
static func columns(figure: String) -> int:
	return int(entry(figure).get("colonnes", 4))


## Image montrée à l'arrêt dans la rangée [param row] (« arret » de la fiche, 0 par défaut).
static func rest_column(figure: String, row: String) -> int:
	return int((entry(figure).get("arret", {}) as Dictionary).get(row, 0))


## Colonnes du cycle de marche (« marche » de la fiche) : toutes par défaut ; une planche dont la
## colonne 0 est la pose debout marche sur les suivantes.
static func walk_columns(figure: String) -> Array[int]:
	var out: Array[int] = []
	for c: Variant in entry(figure).get("marche", []):
		out.append(int(c))
	if out.is_empty():
		for c in columns(figure) if has_art(figure) else 4:
			out.append(c)
	return out


## Image du grand pas (élan d'une frappe en combat) : « grand_pas » de la fiche, 1 par défaut.
static func stride_column(figure: String) -> int:
	return int(entry(figure).get("grand_pas", 1))


## Longueur d'un pas au sol (m) : celle de la planche, sinon une part de la taille.
static func step_m(figure: String) -> float:
	var own: Variant = entry(figure).get("pas_m", null)
	return float(own) if own != null else height_m(figure) * STEP_OF_HEIGHT


## Personnage [param figure] à l'échelle verticale [param px_per_m] de la carte, agrandi de
## [param size] (`taille_figures` du lieu) : son pas s'allonge d'autant, pour que ses pieds
## suivent toujours le sol.
static func create(figure: String, px_per_m: float, size: float = 1.0) -> Figure2D:
	var node := Figure2D.new()
	node.who = figure
	node.name = "Figure_" + figure
	node.height_px = height_m(figure) * px_per_m * size
	node._fps = float(data().get("images_par_seconde", 8.0))
	node._cols = columns(figure) if has_art(figure) else 4
	node._step_m = step_m(figure) * size
	return node


func _ready() -> void:
	add_to_group(GROUP)
	if is_masked(who):
		visible = false  # pas encore peint : jamais de silhouette neutre à l'écran (règle 10)
	if has_art(who):
		sprite = Sprite2D.new()
		sprite.name = "Planche"
		sprite.texture = load(str(entry(who).planche)) as Texture2D
		sprite.hframes = _cols
		sprite.vframes = 4
		sprite.centered = false
		var frame_size := sprite.texture.get_size() / Vector2(_cols, 4)
		var ratio := height_px / frame_size.y
		sprite.scale = Vector2(ratio, ratio)
		sprite.offset = Vector2(-frame_size.x / 2.0, -frame_size.y + foot_gap(sprite.texture, 4))
		add_child(sprite)
		if not BodyLife2D.inert(who):
			life = BodyLife2D.attach(sprite, who, global_position)
	_show_frame()


## Regarde vers [param direction] (px écran) ; marche si [param moving].
func set_motion(direction: Vector2, moving: bool) -> void:
	if direction.length() > 0.01:
		facing = direction_name(direction)
	if walking != moving:
		walking = moving
		_clock = 0.0
		_steps = 0.0
	_show_frame()


## Avance la marche de [param meters] parcourus (au pas, ou en courant si [param running]).
func advance(meters: float, running: bool = false) -> void:
	_driven = true
	_steps += meters / stride(running)
	_show_frame()


## Pas entiers posés depuis le départ (bruit de pas).
func steps_done() -> int:
	return int(_steps)


static func direction_name(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "droite" if direction.x > 0.0 else "gauche"
	return "bas" if direction.y > 0.0 else "haut"


## Orientation du récit (radians, 0 = haut de l'écran) → direction de la planche.
static func yaw_name(yaw: float) -> String:
	return direction_name(Vector2(-sin(yaw), -cos(yaw)))


## Longueur d'un pas (m), au pas ou en courant.
func stride(running: bool = false) -> float:
	return _step_m * (RUN_STRIDE if running else 1.0)


## Image de la rangée : un cycle de marche fait deux pas ; à l'arrêt, la pose debout.
func column() -> int:
	if walking:
		var cycle := walk_columns(who) if has_art(who) else [0, 1, 2, 3]
		return cycle[int(_steps * cycle.size() / 2.0) % cycle.size()]
	return rest_column(who, facing)


## Hauteur du rebond (px, vers le haut) : le corps monte au milieu de chaque pas.
func bob() -> float:
	return absf(sin(_steps * PI)) * height_px * BOB if walking else 0.0


func _process(delta: float) -> void:
	if life != null and is_visible_in_tree():
		life.step(delta, not walking, facing, Settings.values.switch("mouvements_reduits"))
	# Sans [method advance] (personnage mené par le temps) : deux pas par cycle de la planche.
	if walking and not _driven:
		_clock += delta
		_steps = _clock * _fps * 2.0 / float(walk_columns(who).size() if has_art(who) else 4)
		_show_frame()


func _show_frame() -> void:
	if sprite != null:
		sprite.frame = int(ROWS.get(facing, 0)) * _cols + column()
		sprite.position.y = -bob()
	queue_redraw()


func _draw() -> void:
	# Ombre douce sous les pieds (sous la planche, enfant dessiné après) : le corps touche le sol ;
	# elle se resserre un peu quand le corps monte au milieu du pas.
	var w := height_px * 0.32
	var shrink := 1.0 - bob() / maxf(height_px, 1.0) * 4.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, w * 0.62 * shrink, Color(0, 0, 0, SHADOW_ALPHA))
	draw_circle(Vector2.ZERO, w * 0.42 * shrink, Color(0, 0, 0, SHADOW_ALPHA))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if sprite != null:
		return
	# Silhouette neutre : volume, sans faux dessin.
	draw_rect(Rect2(-w / 2.0, -height_px, w, height_px * 0.8), Color("3a4a7a"))
	draw_circle(Vector2(0, -height_px * 0.85), w * 0.45, Color("4a5a8a"))
