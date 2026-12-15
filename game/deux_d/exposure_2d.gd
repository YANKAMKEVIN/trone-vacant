class_name Exposure2D
extends RefCounted
## Relève des ombres d'un lieu peint sombre (remarque de Kevin du 15/12 : « les personnages sont
## hyper sombres et l'environnement aussi ») : une courbe de gamma posée après le rendu du monde
## (WorldEnvironment, canevas jusqu'à la couche 0), sous le récit et les commandes. La luminosité
## moyenne de chaque peinture est mesurée hors du jeu (`tools/assets/mesure_luminance.py`).

const DATA: String = "res://data/deux_d/luminance.json"
## Luminosité moyenne visée à l'écran (0..1) et relève la plus forte [D].
const TARGET: float = 0.36
const LIFT_MAX: float = 1.9
const STEPS: int = 32

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA)
	return _data


## Luminosité moyenne (0..1) de la peinture de [param id] ([param key] : « lieux » ou « combats »), -1 sans mesure.
static func painted_mean(id: String, key: String = "lieux") -> float:
	return float((data().get(key, {}) as Dictionary).get(id, -1.0))


## Luminosité perçue d'une teinte de lumière (CanvasModulate).
static func tint_gain(tint: Color) -> float:
	return clampf(0.2126 * tint.r + 0.7152 * tint.g + 0.0722 * tint.b, 0.05, 2.0)


## Relève (exposant 1/gamma ≥ 1) qui amène une moyenne [param mean] vers [param target] ;
## 1 si la scène est déjà assez claire ou sans mesure.
static func lift_for(mean: float, target: float = TARGET) -> float:
	if mean <= 0.0 or mean >= target:
		return 1.0
	return clampf(log(mean) / log(target), 1.0, LIFT_MAX)


## Courbe 0..1 → 0..1 : relève les ombres sans brûler les clairs (gamma).
static func curve(lift: float) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array()
	g.colors = PackedColorArray()
	for i in STEPS + 1:
		var x := float(i) / float(STEPS)
		var y := pow(x, 1.0 / lift)
		g.add_point(x, Color(y, y, y))
	var tex := GradientTexture1D.new()
	tex.gradient = g
	tex.width = 256
	return tex


## Pose la relève sous [param parent] (rien si la scène est assez claire). [param env] : un
## Environment déjà posé (combat) à compléter, sinon un WorldEnvironment canevas est créé.
static func apply(parent: Node, mean: float, env: Environment = null) -> float:
	var lift := lift_for(mean)
	if lift <= 1.0:
		return 1.0
	var e := env
	if e == null:
		var world := WorldEnvironment.new()
		world.name = "Releve"
		e = Environment.new()
		e.background_mode = Environment.BG_CANVAS
		e.background_canvas_max_layer = 0
		e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		world.environment = e
		parent.add_child(world)
	e.adjustment_enabled = true
	e.adjustment_color_correction = curve(lift)
	return lift
