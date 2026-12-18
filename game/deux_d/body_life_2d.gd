class_name BodyLife2D
extends RefCounted
## La vie d'un corps peint à l'arrêt ([Figure2D], [BattleStage2D]) : il respire et cligne des yeux
## (`data/deux_d/yeux.json`). Chaque corps a son rythme : deux voisins ne respirent jamais ensemble.
## Avec « mouvements réduits », la respiration s'arrête et seules les paupières bougent.

const SHADER: Shader = preload("res://game/deux_d/body_life_2d.gdshader")
const DATA: String = "res://data/deux_d/yeux.json"
## Durée d'une respiration (s), entre ces deux valeurs selon le corps [D].
const BREATH: Vector2 = Vector2(3.1, 4.3)
## Descente des épaules à l'expiration, en part de la hauteur de la case [D].
const DEPTH: float = 0.018
## Report du poids d'une jambe sur l'autre : amplitude (part de la largeur de case) et durée (s) [D].
const SWAY: float = 0.012
const SWAY_SECONDS: float = 7.0
## Temps entre deux clignements et durée d'un clignement (s) [D].
const BLINK_EVERY: Vector2 = Vector2(2.6, 5.4)
const BLINK_SECONDS: float = 0.18

static var _data: Dictionary = {}

var material: ShaderMaterial
var who: String = ""
var time: float = 0.0
## Rythme propre au corps, 0 à 1.
var pace: float = 0.0


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA)
	return _data


static func eyes(figure: String, row: String) -> Array:
	return ((data().get("yeux", {}) as Dictionary).get(figure, {}) as Dictionary).get(row, [])


## Vrai pour un objet peint comme un personnage (poteau, mannequin) : il ne vit pas.
static func inert(figure: String) -> bool:
	return figure in data().get("objets", [])


## Vie de [param figure] sur la planche de [param sprite] ; [param seed_at] (sa place) règle son rythme.
static func attach(sprite: Sprite2D, figure: String, seed_at: Vector2) -> BodyLife2D:
	var life := BodyLife2D.new()
	life.who = figure
	life.pace = pace_of(figure, seed_at)
	life.time = life.pace * 20.0
	var cell := sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes)
	life.material = ShaderMaterial.new()
	life.material.shader = SHADER
	life.material.set_shader_parameter("grid", Vector2(sprite.hframes, sprite.vframes))
	life.material.set_shader_parameter("cell", cell)
	life.material.set_shader_parameter("depth", cell.y * DEPTH)
	life.material.set_shader_parameter("sway_px", cell.x * SWAY)
	sprite.material = life.material
	return life


static func pace_of(figure: String, at: Vector2) -> float:
	return fposmod(float(figure.hash() % 997) / 997.0 + at.x * 0.0137 + at.y * 0.0071, 1.0)


## Avance de [param delta] ; [param resting] : le corps montre sa pose debout, tourné vers [param row].
func step(delta: float, resting: bool, row: String, calm: bool) -> void:
	time += delta
	material.set_shader_parameter("exhale", exhale(time, pace) if resting and not calm else 0.0)
	material.set_shader_parameter("sway", sway(time, pace) if resting and not calm else 0.0)
	var seen := eyes(who, row) if resting else []
	for i in 2:
		var eye: Array = seen[i] if i < seen.size() else [0, 0, 0, 0]
		material.set_shader_parameter(["eye_a", "eye_b"][i], Vector4(eye[0], eye[1], eye[2], eye[3]))
	material.set_shader_parameter("lids", lids(time, pace) if not seen.is_empty() else 0.0)


## Souffle à l'instant [param t] : 0 = pose peinte, 1 = expiré. On expire plus longtemps qu'on inspire.
static func exhale(t: float, body_pace: float) -> float:
	var phase := fposmod(t / lerpf(BREATH.x, BREATH.y, body_pace), 1.0)
	return smoothstep(0.0, 0.5, phase) * (1.0 - smoothstep(0.62, 1.0, phase))


## Balancement à l'instant [param t] : -1 à 1, lent, propre à chaque corps.
static func sway(t: float, body_pace: float) -> float:
	return sin((t / (SWAY_SECONDS * lerpf(0.8, 1.25, body_pace)) + body_pace) * TAU)


## Paupières à l'instant [param t] : 0 = ouvertes, 1 = fermées. Un clignement sur quatre est double.
static func lids(t: float, body_pace: float) -> float:
	var every := lerpf(BLINK_EVERY.x, BLINK_EVERY.y, body_pace)
	var turn := floori(t / every)
	var into := fposmod(t, every) - 0.6 * float(posmod(turn * 7, 5)) / 5.0
	if turn % 4 == 3 and into > BLINK_SECONDS * 1.4:
		into -= BLINK_SECONDS * 1.4
	if into < 0.0 or into > BLINK_SECONDS:
		return 0.0
	return sin(into / BLINK_SECONDS * PI)
