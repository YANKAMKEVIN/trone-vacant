class_name PadFocus
extends RefCounted
## Parcours d'un écran à la manette (docs/tech/manette.md). Logique pure : la cible suivante dans
## une direction, parmi des rectangles à l'écran, et la répétition quand on garde la direction.

## Plus l'écart de côté pèse, plus on reste dans la ligne ou la colonne [D].
const SIDE_WEIGHT: float = 2.5

var delay: float = 0.38
var interval: float = 0.11
var _held: Vector2i = Vector2i.ZERO
var _wait: float = 0.0


static func from_settings(navigation: Dictionary) -> PadFocus:
	var f := PadFocus.new()
	f.delay = float(navigation.get("delai_repetition_s", f.delay))
	f.interval = float(navigation.get("intervalle_repetition_s", f.interval))
	return f


## Indice dans [param rects] de la cible la plus proche depuis [param from] dans la direction
## [param dir] (un pas de croix), ou -1 s'il n'y a rien de ce côté. Une cible compte si son centre
## est devant (au-delà du bord de départ, ou au moins plus loin que le centre de départ).
static func pick(from: Rect2, rects: Array[Rect2], dir: Vector2i) -> int:
	var d := Vector2(dir).normalized()
	if d == Vector2.ZERO:
		return -1
	var origin := from.get_center()
	var best := -1
	var best_score := INF
	for i in rects.size():
		var r := rects[i]
		if r == from:
			continue
		var offset := r.get_center() - origin
		var ahead := offset.dot(d)
		if ahead <= 1.0:
			continue
		var side := absf(offset.dot(Vector2(-d.y, d.x)))
		# Recouvrement dans l'autre axe : une cible de la même ligne ne paie pas son écart.
		var overlap := (r.position.y < from.end.y and r.end.y > from.position.y) if dir.x != 0 \
			else (r.position.x < from.end.x and r.end.x > from.position.x)
		var score := ahead + (0.0 if overlap else side * SIDE_WEIGHT)
		if score < best_score:
			best_score = score
			best = i
	return best


## Direction dominante (pas de croix) d'un stick ou d'une croix [param v] au-delà de [param seuil].
static func step_of(v: Vector2, seuil: float = 0.5) -> Vector2i:
	if v.length() < seuil:
		return Vector2i.ZERO
	if absf(v.x) >= absf(v.y):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.y)))


## Pas à faire cette image quand la direction tenue est [param held] : le premier tout de suite,
## puis un toutes les [member interval] s après [member delay] s ; ZERO sinon.
func repeat(held: Vector2i, delta: float) -> Vector2i:
	if held == Vector2i.ZERO:
		_held = held
		return held
	if held != _held:
		_held = held
		_wait = delay
		return held
	_wait -= delta
	if _wait <= 0.0:
		_wait += interval
		return held
	return Vector2i.ZERO
