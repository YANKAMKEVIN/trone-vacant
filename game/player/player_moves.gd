class_name PlayerMoves
extends RefCounted
## Arrêt et demi-tour joués par les clips Mixamo en course ([BodyMoves] décide, [KameModel]
## joue). Le corps avance de l'avance du clip (hanches « racine ») ; l'arrêt se termine par un
## fondu vers le repos et le joystick le coupe à tout moment ; le demi-tour (court) se joue en
## entier, le regard passe de l'autre côté à sa fin.

## Fondu d'entrée et de sortie (s) [D].
const FADE: float = 0.12

var rules: BodyMoves = BodyMoves.load_default()
## Allure en cours : {move, clip, t, length, from (lacet), to (lacet), advance} ; vide sinon.
var current: Dictionary = {}
## Lacet d'arrivée du dernier demi-tour fini (NAN sinon) : le joueur s'y tourne.
var arrived_yaw: float = NAN
## Fondu de sortie d'une allure coupée : {clip, time, weight}.
var _fading: Dictionary = {}


func active() -> bool:
	return not current.is_empty()


## Une mise en scène prend les appuis : aucun arrêt ni fondu ancien ne doit reprendre ensuite.
func cancel_for_scene(model: KameModel) -> void:
	current.clear()
	_fading.clear()
	arrived_yaw = NAN
	model.clear_travel_fx()
	model.pose_clip(model.clip_playing, 0.0, 0.0)


## Commence l'allure [param move] si le modèle a son clip. [param wanted] : lacet demandé.
func start(move: String, model: KameModel, facing: float, wanted: float) -> bool:
	var clip := rules.clip_of(move)
	if not model.has_clip(clip):
		return false
	arrived_yaw = NAN
	current = {"move": move, "clip": clip, "t": 0.0, "length": model.clip_length(clip),
		"from": facing, "to": wanted, "advance": 0.0}
	_fading = {}
	return true


## Un pas de l'allure : rend la vitesse horizontale (x, z) que le corps doit prendre, et met le
## modèle en pose. [param input] : force du joystick (l'arrêt s'arrête s'il est poussé).
## Rend Vector2.INF quand l'allure est finie ou coupée (le joueur reprend la main).
func step(model: KameModel, input: float, delta: float) -> Vector2:
	var move := str(current.move)
	if move == "arret" and input > 0.0:
		_cut(model)
		return Vector2.INF
	current.t = float(current.t) + delta
	var t := float(current.t)
	var length := float(current.length)
	var clip := str(current.clip)
	if t >= length:
		end(model)
		return Vector2.INF
	var anim := model.player.get_animation(ExplorationClips.full_name(clip))
	var advance := ExplorationClips.root_advance(anim, t)
	var dist := advance - float(current.advance)
	current.advance = advance
	var weight := minf(1.0, t / FADE)
	if move == "arret":
		weight = minf(weight, (length - t) / FADE)
	# Sous le clip, la course à la vitesse du clip (le fondu part de la course, pas du repos).
	model.animate(absf(dist) / delta if delta > 0.0 else 0.0, 0.0, delta)
	model.pose_clip(clip, t, weight)
	var yaw := float(current.from)
	var forward := Vector2(-sin(yaw), -cos(yaw))
	return forward * (dist / delta) if delta > 0.0 else Vector2.ZERO


## Fin de l'allure : rend la main ; après un demi-tour, [member arrived_yaw] est le lacet
## d'arrivée.
func end(model: KameModel) -> void:
	var move := str(current.get("move", ""))
	arrived_yaw = float(current.get("to", NAN)) if move == "demi_tour" else NAN
	model.pose_clip(str(current.get("clip", "")), 0.0, 0.0)
	current = {}


## Fondu de sortie d'une allure coupée, à appeler à chaque image (sans effet sinon).
func fade(model: KameModel, delta: float) -> void:
	if _fading.is_empty():
		return
	_fading.weight = float(_fading.weight) - delta / FADE
	model.pose_clip(str(_fading.clip), float(_fading.time), maxf(0.0, float(_fading.weight)))
	if float(_fading.weight) <= 0.0:
		_fading = {}


func _cut(model: KameModel) -> void:
	_fading = {"clip": current.clip, "time": current.t, "weight": model.clip_weight}
	current = {}
