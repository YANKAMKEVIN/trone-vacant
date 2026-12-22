class_name FollowTrail
extends RefCounted
## Les pas du héros, pour que ses compagnons marchent derrière lui ([PartyFollowers]) : une trace
## de points laissés tous les [member spacing] mètres, et la place de chaque suiveur à une
## distance donnée le long de cette trace. Suivre la trace (et non viser le héros en ligne
## droite) fait contourner aux compagnons les murs et les colonnes que le héros a contournés.
## Logique pure (`data/player/compagnons.json`).

const PATH: String = "res://data/player/compagnons.json"

var spacing: float = 0.2
var gap: float = 1.4
var slack: float = 0.35
var catch_rate: float = 2.2
var max_speed: float = 4.4
var acceleration: float = 9.0
var teleport: float = 9.0
var max_followers: int = 2
## Le héros qui revient sur ses pas arrive sur ses compagnons : à moins de [member personal]
## mètres, un compagnon qu'il vient heurter s'écarte de [member side_step] mètres.
var personal: float = 1.3
var side_step: float = 1.2
## Entre la caméra et le héros, un compagnon laisse [member view_gap] mètres de chaque côté du regard.
var view_gap: float = 1.2
## Points de la trace, du plus récent (le héros) au plus ancien.
var points: Array[Vector3] = []


static func load_default() -> FollowTrail:
	return FollowTrail.from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> FollowTrail:
	var trail := FollowTrail.new()
	trail.spacing = maxf(0.05, float(data.get("pas_trace_m", trail.spacing)))
	trail.gap = float(data.get("ecart_m", trail.gap))
	trail.slack = float(data.get("tolerance_m", trail.slack))
	trail.catch_rate = float(data.get("rattrapage_par_m", trail.catch_rate))
	trail.max_speed = float(data.get("vitesse_max", trail.max_speed))
	trail.acceleration = float(data.get("acceleration", trail.acceleration))
	trail.teleport = float(data.get("teleport_m", trail.teleport))
	trail.max_followers = int(data.get("max_visibles", trail.max_followers))
	trail.personal = float(data.get("place_perso_m", trail.personal))
	trail.side_step = float(data.get("ecart_lateral_m", trail.side_step))
	trail.view_gap = float(data.get("degagement_vue_m", trail.view_gap))
	return trail


## Longueur de trace gardée : assez pour le dernier suiveur, un peu plus.
func keep_length() -> float:
	return gap * (max_followers + 1) + 1.0


## Repart de zéro : une trace droite derrière [param at], dans la direction [param back]
## (vecteur horizontal du héros vers l'arrière).
func reset(at: Vector3, back: Vector3) -> void:
	points.clear()
	var dir := Vector3(back.x, 0.0, back.z)
	dir = dir.normalized() if dir.length_squared() > 1e-6 else Vector3.BACK
	var count := int(ceil(keep_length() / spacing)) + 1
	for i in count:
		points.append(at + dir * spacing * i)


## Le héros est en [param at] : pose un point s'il s'est assez éloigné du dernier, et coupe
## la trace trop longue. Le premier point suit toujours le héros.
func record(at: Vector3) -> void:
	if points.is_empty():
		reset(at, Vector3.BACK)
		return
	if points.size() > 1 and at.distance_to(points[1]) < spacing:
		points[0] = at
	else:
		points.insert(0, at)
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
		if total > keep_length():
			points.resize(i + 1)
			return


## Point de la trace à [param distance] mètres derrière le héros (le bout de la trace si
## elle est plus courte).
func point_behind(distance: float) -> Vector3:
	if points.is_empty():
		return Vector3.ZERO
	var left := distance
	for i in range(1, points.size()):
		var step := points[i].distance_to(points[i - 1])
		if step >= left and step > 0.0:
			return points[i - 1].lerp(points[i], left / step)
		left -= step
	return points[points.size() - 1]


## Place visée du suiveur de rang [param rank] (0 = le premier derrière le héros).
func slot(rank: int) -> Vector3:
	return point_behind(gap * (rank + 1))


## Nouvelle vitesse (m/s) d'un suiveur à [param distance] de sa place, qui allait à
## [param speed] : il ralentit en arrivant, accélère s'il est en retard, sans dépasser
## [member max_speed].
func follow_speed(distance: float, speed: float, delta: float) -> float:
	var wanted := clampf((distance - slack) * catch_rate, 0.0, max_speed)
	return move_toward(speed, wanted, acceleration * delta)


## Vrai si le suiveur est trop loin pour marcher jusqu'à sa place (voyage, scène).
func too_far(distance: float) -> bool:
	return distance > teleport


## Où s'écarter quand le héros, en [param hero] et allant à [param hero_velocity] (x, z), vient
## sur le compagnon en [param at] : un point sur le côté où il est déjà, hors du passage.
## Rend [param at] lui-même (Vector3) si le héros ne vient pas sur lui.
func make_way(at: Vector3, hero: Vector3, hero_velocity: Vector2) -> Vector3:
	var to_follower := Vector2(at.x - hero.x, at.z - hero.z)
	if hero_velocity.length() < 0.3 or to_follower.length() > personal:
		return at
	var heading := hero_velocity.normalized()
	if to_follower.dot(heading) <= 0.0:
		return at  # le héros s'éloigne de lui
	var side := Vector2(-heading.y, heading.x)
	var lateral := to_follower.dot(side)
	if absf(lateral) >= side_step:
		return at  # déjà hors du passage
	var sign_side := 1.0 if lateral >= 0.0 else -1.0
	var goal := Vector2(hero.x, hero.z) + heading * to_follower.dot(heading) + side * sign_side * side_step
	return Vector3(goal.x, at.y, goal.y)


## Place [param goal] dégagée du regard : entre le héros et la caméra (angle [param view_yaw]),
## elle glisse du côté [param side] (1 = droite de l'image, -1 = gauche) jusqu'à
## [member view_gap] ; ailleurs, elle ne change pas.
func clear_view(goal: Vector3, hero: Vector3, view_yaw: float, side: float) -> Vector3:
	var back := Vector2(sin(view_yaw), cos(view_yaw))
	var right := Vector2(back.y, -back.x)
	var flat := Vector2(goal.x - hero.x, goal.z - hero.z)
	if flat.dot(back) <= 0.0 or absf(flat.dot(right)) >= view_gap:
		return goal
	var moved := Vector2(hero.x, hero.z) + back * flat.dot(back) + right * side * view_gap
	return Vector3(moved.x, goal.y, moved.y)
