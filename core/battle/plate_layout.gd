class_name PlateLayout
extends RefCounted
## Placement déterministe sans chevauchement : les plaques occupent des cases sous la frise.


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
		candidates.sort_custom(func(a: Vector2, b: Vector2) -> bool:
			return a.distance_squared_to(wanted) < b.distance_squared_to(wanted))
		var placed := Rect2(wanted, size)
		for candidate in candidates:
			var rect := Rect2(candidate, size)
			if out.all(func(other: Rect2) -> bool: return not other.grow(gap * 0.5).intersects(rect)):
				placed = rect
				break
		out.append(placed)
	return out
