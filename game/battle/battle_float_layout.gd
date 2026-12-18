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


## Dernière étape APRÈS bornage et séparation, puis à chaque image de la montée.
static func finish(at: Vector2, extent: Vector2, obstacles: Array[Rect2], bounds: Rect2,
		gap: float) -> Vector2:
	var xs: Array[float] = [clampf(at.x, bounds.position.x, bounds.end.x - extent.x)]
	var ys: Array[float] = [clampf(at.y, bounds.position.y, bounds.end.y - extent.y)]
	var initial := Vector2(xs[0], ys[0])
	var initial_rect := Rect2(initial, extent).grow(gap)
	if not obstacles.any(func(other: Rect2) -> bool: return initial_rect.intersects(other)):
		return initial
	for obstacle in obstacles:
		xs.append(clampf(obstacle.position.x - extent.x - gap, bounds.position.x, bounds.end.x - extent.x))
		xs.append(clampf(obstacle.end.x + gap, bounds.position.x, bounds.end.x - extent.x))
		ys.append(clampf(obstacle.position.y - extent.y - gap, bounds.position.y, bounds.end.y - extent.y))
		ys.append(clampf(obstacle.end.y + gap, bounds.position.y, bounds.end.y - extent.y))
	var best := Vector2(xs[0], ys[0])
	var score := INF
	for y in ys:
		for x in xs:
			var candidate := Vector2(x, y)
			var distance := candidate.distance_squared_to(at)
			if distance >= score:
				continue
			var rect := Rect2(candidate, extent).grow(gap)
			if obstacles.any(func(other: Rect2) -> bool: return rect.intersects(other)):
				continue
			score = distance
			best = candidate
	return best


static func move(label: Label, wanted: Vector2, hud: BattleHud) -> void:
	if hud.stage is BattleStage2D:
		label.position = wanted
		return
	var obstacles: Array[Rect2] = []
	for plate: EnemyPlate in hud._plates.values():
		if plate.visible:
			obstacles.append(plate.card_rect())
	for other: Control in hud._float_layer.get_children():
		if other != label:
			obstacles.append(Rect2(other.position, other.get_combined_minimum_size()))
	if label.has_meta("float_uid"):
		for fighter in hud.battle.fighters:
			var figure := hud.stage.figure(fighter.uid)
			if not fighter.active or figure == null or not figure.visible:
				continue
			var body := BattleFloatAnchor.sample(hud.stage, fighter.uid)
			if not body.is_empty():
				obstacles.append(body.rect)
	for control: Control in [hud._card_column, hud.order_bar, hud.actions]:
		if control.visible:
			obstacles.append(control.get_rect())
	var outline := float(label.get_theme_constant("outline_size"))
	var gap := UiTokens.size("combat_flottant_plaque_ecart") + outline
	label.position = finish(wanted, label.get_combined_minimum_size(), obstacles,
		Rect2(outline, hud._plate_top() + outline, hud.size.x - outline * 2.0,
			hud.size.y - hud._plate_top() - outline * 2.0), gap)


static func start(label: Label, uid: String, fallback: Vector2, hud: BattleHud) -> void:
	if hud.stage is BattleStage2D:
		move(label, fallback, hud)
		return
	var sample_ := BattleFloatAnchor.sample(hud.stage, uid)
	if sample_.is_empty():
		move(label, fallback, hud)
		return
	label.set_meta("float_uid", uid)
	var best := fallback
	var score := INF
	var selected := 1
	for side in [1, -1]:
		move(label, BattleFloatAnchor.preferred(sample_, label.get_combined_minimum_size(), side), hud)
		var distance := (label.position + label.get_combined_minimum_size() * 0.5).distance_squared_to(sample_.point)
		if distance < score:
			score = distance
			best = label.position
			selected = side
	label.set_meta("float_side", selected)
	label.position = best


static func _animate(label: Label, at: Vector2, progress: float, hud: BattleHud) -> void:
	var wanted := at - Vector2(0, UiTokens.size("combat_flottant_ascension") * progress)
	if label.has_meta("float_uid") and not hud.stage is BattleStage2D:
		var sample_ := BattleFloatAnchor.sample(hud.stage, str(label.get_meta("float_uid")))
		if not sample_.is_empty():
			wanted = BattleFloatAnchor.preferred(sample_, label.get_combined_minimum_size(),
				int(label.get_meta("float_side", 1))) - Vector2(0, UiTokens.size("combat_flottant_ascension") * progress)
	move(label, wanted, hud)


static func rise(tween: Tween, label: Label, at: Vector2, hud: BattleHud) -> void:
	var duration := UiTokens.duration("combat_flottant_montee") / hud.stage.speed
	var fade := UiTokens.duration("combat_flottant_fondu") / hud.stage.speed
	var delay := UiTokens.duration("combat_flottant_fondu_delai") / hud.stage.speed
	tween.tween_property(label, "modulate:a", 0.0, fade).set_delay(delay)
	tween.tween_method(func(p: float) -> void: _animate(label, at, p, hud), 0.0, 1.0, duration)
	if not hud.stage is BattleStage2D:
		tween.tween_method(func(p: float) -> void: _animate(label, at, p, hud),
			1.0, 1.0, maxf(0.0, fade + delay - duration)).set_delay(duration)
