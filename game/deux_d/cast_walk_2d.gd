class_name CastWalk2D
extends RefCounted
## Mise en scène 2D : un personnage posé dans le lieu marche jusqu'à un point pendant une scène
## (`{"evenement": "marche", "id": "<acteur>", "vers": [x, z], "vitesse": m/s}`, retour de Kevin :
## « Ngono l'attend à la porte » alors qu'Essomba n'avait pas bougé). La scène ne s'arrête pas :
## on la fait attendre avec une étape « attendre » de la durée du trajet. Les acteurs dont
## la condition « si » vient de changer sont d'abord montrés ou retirés ; sans « id », l'événement
## met seulement la distribution à jour (un personnage arrivé à la porte s'efface).

const DEFAULT_SPEED: float = 2.2


## Durée (s) du trajet de [param from] à [param to] (mètres du plan) à [param speed] m/s.
static func duration(from: Vector2, to: Vector2, speed: float) -> float:
	return from.distance_to(to) / maxf(0.1, speed)


static func run(place: Place2D, step: Dictionary) -> void:
	place.refresh_cast()
	var figure := place.member(str(step.get("id", "")))
	var to: Array = step.get("vers", [])
	if figure == null or to.size() < 2:
		return
	var goal := Vector2(float(to[0]), float(to[1]))
	var from_px := figure.position
	var to_px := place.layout.to_px(goal)
	var scale := place.layout.scale
	var length := duration((from_px) / scale, to_px / scale, float(step.get("vitesse", DEFAULT_SPEED)))
	figure.set_motion((to_px - from_px).normalized(), length > 0.0)
	var tween := place.create_tween()
	tween.tween_method(func(k: float) -> void:
		var at := from_px.lerp(to_px, k)
		figure.advance(((at - figure.position) / scale).length())
		figure.position = at, 0.0, 1.0, maxf(0.01, length))
	tween.tween_callback(func() -> void: figure.set_motion(Vector2.ZERO, false))
