class_name GestureMotion
extends RefCounted
## Gestes contextuels d'exploration (sauter un fossé, grimper un rebord, enjamber, se glisser
## sous une branche) : les passages d'un lieu, ce que le bouton d'action propose, et la
## trajectoire du corps pendant le geste. Logique pure (`data/player/gestes.json`, section
## `passages` des lieux).
##
## Un passage : {id, geste, a: [x, z], b: [x, z], deux_sens (vrai par défaut), si}. Il s'offre
## à chaque extrémité permise, avec le geste de ce sens (le retour de « grimper » est
## « descendre »).

const PATH: String = "res://data/player/gestes.json"

var gestures: Dictionary = {}
var radius: float = 1.1
## Fondu (s) entre le déplacement et le clip d'un geste, à l'entrée et à la sortie.
var fade_s: float = 0.12


static func load_default() -> GestureMotion:
	return GestureMotion.from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> GestureMotion:
	var motion := GestureMotion.new()
	var found: Variant = data.get("gestes", {})
	motion.gestures = found if found is Dictionary else {}
	motion.radius = float(data.get("rayon", motion.radius))
	motion.fade_s = float(data.get("fondu_s", motion.fade_s))
	return motion


## Réglages du geste [param id] ({} s'il est inconnu).
func gesture(id: String) -> Dictionary:
	var found: Variant = gestures.get(id, {})
	return found if found is Dictionary else {}


## Offres d'un passage : [{id, geste, from: Vector2, to: Vector2, verbe}], une par sens permis.
## Un passage au geste inconnu ou sans extrémités n'offre rien (signalé par check_data).
func offers(passage: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var kind := str(passage.get("geste", ""))
	var a: Variant = passage.get("a", [])
	var b: Variant = passage.get("b", [])
	if gesture(kind).is_empty() or not (a is Array and b is Array) or a.size() < 2 or b.size() < 2:
		return result
	var from := Vector2(float(a[0]), float(a[1]))
	var to := Vector2(float(b[0]), float(b[1]))
	var id := str(passage.get("id", kind))
	result.append({"id": id, "geste": kind, "from": from, "to": to,
		"verbe": str(gesture(kind).get("verbe", ""))})
	if bool(passage.get("deux_sens", true)):
		var back := str(gesture(kind).get("retour", kind))
		if not gesture(back).is_empty():
			result.append({"id": id + "_retour", "geste": back, "from": to, "to": from,
				"verbe": str(gesture(back).get("verbe", ""))})
	return result


## Durée (s) du geste [param kind] sur [param distance] mètres : fixe, ou réglée sur la vitesse
## (`vitesse_m_s`, le plané : distance ÷ vitesse, de 0,8 à 6 s).
func duration(kind: String, distance: float = 0.0) -> float:
	var g := gesture(kind)
	var speed := float(g.get("vitesse_m_s", 0.0))
	if speed > 0.0 and distance > 0.0:
		return clampf(distance / speed, 0.8, 6.0)
	return maxf(0.05, float(g.get("duree", 0.7)))


## Le corps au temps [param t] (0 → 1) du geste [param kind], de [param start] à [param end] :
## {position: Vector3, crouch: m d'abaissement, glide: 0 → 1 (corps en vol plané),
## speed_ratio: part de l'avance faite à cet instant}. Départ et arrivée exacts aux bornes.
## Le plané avance à vitesse constante et descend doucement, après un petit élan.
## Avec [param with_clip] (le corps joue le clip Mixamo du geste) : l'arc vaut `arc_clip_m` et
## le corps ne s'abaisse pas (le clip le fait) ; [param pace] peut donner le rythme du clip :
## `ahead` (part de l'avance faite) et `rise` (part de la montée faite), qui remplacent les
## courbes du geste.
func sample(kind: String, start: Vector3, end: Vector3, t: float, with_clip: bool = false,
		pace: Dictionary = {}) -> Dictionary:
	var g := gesture(kind)
	var s := clampf(t, 0.0, 1.0)
	var ahead := _ease(s)
	var rise := ahead
	var glide := 0.0
	if bool(g.get("plane", false)):
		ahead = s
		rise = s * s
		glide = minf(1.0, minf(s * 6.0, (1.0 - s) * 6.0))
	if bool(g.get("accroche", false)):
		# Balancier au bout de la corde : penché en avant, un peu de souffle de vitesse.
		glide = 0.5 * minf(1.0, minf(s * 6.0, (1.0 - s) * 6.0))
	if bool(g.get("montee_d_abord", false)):
		rise = _ease(clampf(s / 0.6, 0.0, 1.0))
		ahead = _ease(clampf((s - 0.35) / 0.65, 0.0, 1.0))
	if s >= 1.0:
		pace = {}  # arrivée exacte
	ahead = float(pace.get("ahead", ahead))
	rise = float(pace.get("rise", rise))
	var flat := Vector2(start.x, start.z).lerp(Vector2(end.x, end.z), ahead)
	var bump := 4.0 * s * (1.0 - s)
	var arc := float(g.get("arc_m", 0.0))
	if with_clip:
		arc = float(g.get("arc_clip_m", arc))
	var y := lerpf(start.y, end.y, rise) + arc * bump
	return {"position": Vector3(flat.x, y, flat.y),
		"crouch": 0.0 if with_clip else float(g.get("accroupi", 0.0)) * bump, "glide": glide,
		"speed_ratio": ahead}


## Le clip du geste à l'instant [param t] (0 → 1) d'un geste de [param duration] s :
## {time: s dans le clip de [param clip_length] s, étiré sur le geste ; weight : fondu d'entrée et
## de sortie de `fondu_s` secondes}.
func clip_frame(t: float, clip_length: float, duration: float) -> Dictionary:
	var s := clampf(t, 0.0, 1.0)
	var fade := maxf(0.001, fade_s)
	var elapsed := s * duration
	var left := (1.0 - s) * duration
	return {"time": s * clip_length, "weight": clampf(minf(elapsed, left) / fade, 0.0, 1.0)}


## Temps (s) du signal lumineux qui précède le geste [param kind] (0 : aucun).
func signal_time(kind: String) -> float:
	return maxf(0.0, float(gesture(kind).get("signal_s", 0.0)))


## Hauteur (m) du point d'ancrage au-dessus de l'arrivée pour une accroche (0 : pas de corde).
func anchor_height(kind: String) -> float:
	var g := gesture(kind)
	return float(g.get("ancre_m", 0.0)) if bool(g.get("accroche", false)) else 0.0


static func _ease(s: float) -> float:
	return s * s * (3.0 - 2.0 * s)


## Vrai si l'équipe permet le geste [param kind] (`requiert_equipe` : le héros [param chief] ou
## un membre de [param active] en fait partie ; sans liste, toujours).
func team_allows(kind: String, chief: String, active: Array[String]) -> bool:
	var needed: Variant = gesture(kind).get("requiert_equipe", [])
	if not needed is Array or (needed as Array).is_empty():
		return true
	if chief in needed:
		return true
	for member in active:
		if member in needed:
			return true
	return false
