class_name PlateLayout
extends RefCounted
## Placement déterministe sans chevauchement : les plaques occupent des cases sous la frise.
## Descendre coûte [constant DOWN_COST] fois plus : une plaque descendue se pose sur la tête du
## combattant (soldat B, contrôle du Mac, lot 5 de la 2D).

const DOWN_COST: float = 3.0  # [D]
## Deux plaques restent à [param gap] l'une de l'autre au moins (les noms ne se collent plus).


static func arrange(anchors: Array[Vector2], sizes: Array[Vector2], bounds: Rect2,
		gap: float) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i in anchors.size():
		var size := sizes[i]
		var wanted := anchors[i] - Vector2(size.x * 0.5, size.y)
		wanted.x = clampf(wanted.x, bounds.position.x, maxf(bounds.position.x, bounds.end.x - size.x))
		wanted.y = clampf(wanted.y, bounds.position.y, maxf(bounds.position.y, bounds.end.y - size.y))
		var candidates: Array[Vector2] = [wanted]
		for y in range(int(bounds.position.y), int(bounds.end.y - size.y) + 1,
				maxi(1, int(size.y + gap))):
			for x in range(int(bounds.position.x), int(bounds.end.x - size.x) + 1,
					maxi(1, int(size.x + gap))):
				candidates.append(Vector2(x, y))
		for other in out:  # juste à côté, au-dessus ou au-dessous d'une plaque déjà posée
			for c: Vector2 in [Vector2(other.end.x + gap, wanted.y), Vector2(other.position.x - size.x - gap, wanted.y),
					Vector2(wanted.x, other.position.y - size.y - gap), Vector2(wanted.x, other.end.y + gap)]:
				if bounds.encloses(Rect2(c, size)):
					candidates.append(c)
		candidates.sort_custom(func(a: Vector2, b: Vector2) -> bool:
			return _cost(a - wanted) < _cost(b - wanted))
		var placed := Rect2(wanted, size)
		for candidate in candidates:
			var rect := Rect2(candidate, size)
			if out.all(func(other: Rect2) -> bool: return not other.grow(gap - 0.01).intersects(rect)):
				placed = rect
				break
		out.append(placed)
	return out


static func _cost(d: Vector2) -> float:
	return d.x * d.x + d.y * d.y * (DOWN_COST * DOWN_COST if d.y > 0.0 else 1.0)
