class_name BattleFloatLayout
extends RefCounted
## Le bornage sous la file des tours peut rabattre plusieurs chiffres sur la même ligne.

static func separate(at: Vector2, extent: Vector2, labels: Array, width: float) -> Vector2:
	var gap := UiTokens.size("combat_plaque_ecart")
	for label: Control in labels:
		var other := Rect2(label.position, label.get_combined_minimum_size())
		if not Rect2(at, extent).grow(gap * 0.5).intersects(other):
			continue
		var right := other.end.x + gap
		if right + extent.x <= width - gap:
			at.x = right
		else:
			at.x = maxf(gap, other.position.x - extent.x - gap)
		if Rect2(at, extent).grow(gap * 0.5).intersects(other):
			at.y = other.end.y + gap
	return at
