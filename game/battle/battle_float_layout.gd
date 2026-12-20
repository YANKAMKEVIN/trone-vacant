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


static func move(label: Label, wanted: Vector2, hud: BattleHud) -> bool:
	if hud.stage is BattleStage2D:
		label.position = wanted
		return true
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
	for child in hud.get_parent().get_children():
		if child is AttackWindow and child.visible:
			obstacles.append(child.button_rect())
			var radius := UiTokens.size("attaque_anneau_depart")
			obstacles.append(Rect2(child.ring_center() - Vector2.ONE * radius, Vector2.ONE * radius * 2.0))
			if child.airy:
				var font := UiStyle.font(UiStyle.TEXT_FONT)
				for caption in child.compact_labels():
					var fs := int(caption.fs)
					var width := font.get_string_size(caption.text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
					var origin: Vector2 = caption.center + Vector2(-width * 0.5, fs * 0.35)
					obstacles.append(CombatUi.defense_support_bounds(font, fs, caption.text, origin))
	var outline := float(label.get_theme_constant("outline_size"))
	var gap := UiTokens.size("combat_flottant_plaque_ecart") + outline
	var bounds := Rect2(outline, hud._plate_top() + outline, hud.size.x - outline * 2.0,
		hud.size.y - hud._plate_top() - outline * 2.0)
	if label.has_meta("float_uid") and label.has_meta("float_side"):
		var body := BattleFloatAnchor.sample(hud.stage, str(label.get_meta("float_uid")))
		if not body.is_empty():
			if int(label.get_meta("float_side")) > 0:
				var left := maxf(bounds.position.x, body.rect.end.x + gap)
				bounds = Rect2(left, bounds.position.y, bounds.end.x - left, bounds.size.y)
			else:
				bounds.size.x = minf(bounds.end.x, body.rect.position.x - gap) - bounds.position.x
	if bounds.size.x < label.get_combined_minimum_size().x:
		return false
	var at := finish(wanted, label.get_combined_minimum_size(), obstacles, bounds, gap)
	var protected := Rect2(at, label.get_combined_minimum_size()).grow(gap)
	if obstacles.any(func(other: Rect2) -> bool: return protected.intersects(other)):
		return false
	label.position = at
	return true


static func start(label: Label, uid: String, fallback: Vector2, hud: BattleHud) -> void:
	if hud.stage is BattleStage2D:
		move(label, fallback, hud)
		return
	var sample_ := BattleFloatAnchor.sample(hud.stage, uid)
	if sample_.is_empty():
		move(label, fallback, hud)
		return
	label.set_meta("float_uid", uid)
	label.set_meta("float_progress", 0.0)
	var inherited := 0
	for other in hud._float_layer.get_children():
		if other != label and str(other.get_meta("float_uid", "")) == uid:
			inherited = int(other.get_meta("float_side", 0))
			break
	var sides: Array[int] = [1, -1]
	if inherited != 0:
		sides[0] = inherited
		sides[1] = -inherited
	var best := fallback
	var score := INF
	var selected := sides[0]
	for side in sides:
		label.set_meta("float_side", side)
		if not move(label, BattleFloatAnchor.preferred(sample_, label.get_combined_minimum_size(), side), hud):
			continue
		var distance := (label.position + label.get_combined_minimum_size() * 0.5).distance_squared_to(sample_.point)
		if distance < score:
			score = distance
			best = label.position
			selected = side
		if inherited != 0:
			break  # une zone déjà utilisée prime sur un côté opposé légèrement plus proche
	label.set_meta("float_side", selected)
	label.position = best
	if inherited != 0 and inherited != selected:
		_group_side(label, hud, selected)


static func _animate(label: Label, at: Vector2, progress: float, hud: BattleHud) -> void:
	label.set_meta("float_progress", progress)
	var wanted := at - Vector2(0, UiTokens.size("combat_flottant_ascension") * progress)
	if label.has_meta("float_uid") and not hud.stage is BattleStage2D:
		var sample_ := BattleFloatAnchor.sample(hud.stage, str(label.get_meta("float_uid")))
		if not sample_.is_empty():
			wanted = BattleFloatAnchor.preferred(sample_, label.get_combined_minimum_size(),
				int(label.get_meta("float_side", 1))) - Vector2(0, UiTokens.size("combat_flottant_ascension") * progress)
	if not move(label, wanted, hud) and label.has_meta("float_side"):
		_group_side(label, hud, -int(label.get_meta("float_side")))


## Si une caméra ferme un côté, les nombres du même corps changent de zone ensemble.
static func _group_side(label: Label, hud: BattleHud, side: int) -> void:
	var uid := str(label.get_meta("float_uid", ""))
	var sample_ := BattleFloatAnchor.sample(hud.stage, uid)
	if sample_.is_empty():
		return
	for other: Label in hud._float_layer.get_children():
		if str(other.get_meta("float_uid", "")) == uid:
			other.set_meta("float_side", side)
	for other: Label in hud._float_layer.get_children():
		if str(other.get_meta("float_uid", "")) == uid:
			var wanted := BattleFloatAnchor.preferred(sample_, other.get_combined_minimum_size(), side)
			wanted.y -= UiTokens.size("combat_flottant_ascension") * float(other.get_meta("float_progress", 0.0))
			move(other, wanted, hud)


static func rise(tween: Tween, label: Label, at: Vector2, hud: BattleHud) -> void:
	var duration := UiTokens.duration("combat_flottant_montee") / hud.stage.speed
	var fade := UiTokens.duration("combat_flottant_fondu") / hud.stage.speed
	var delay := UiTokens.duration("combat_flottant_fondu_delai") / hud.stage.speed
	tween.tween_property(label, "modulate:a", 0.0, fade).set_delay(delay)
	tween.tween_method(func(p: float) -> void: _animate(label, at, p, hud), 0.0, 1.0, duration)
	if not hud.stage is BattleStage2D:
		tween.tween_method(func(p: float) -> void: _animate(label, at, p, hud),
			1.0, 1.0, maxf(0.0, fade + delay - duration)).set_delay(duration)


## Fixer le style AVANT la mesure : rectangles et ancrage suivent les glyphes réels.
static func style_3d(label: Label, kind: String, stage: BattleStage) -> void:
	if stage is BattleStage2D or kind not in ["mot", "faiblesse"] or label.text.is_valid_int():
		return
	label.add_theme_font_override("font", UiStyle.font(UiStyle.TEXT_FONT))
	label.add_theme_font_size_override("font_size", UiTokens.font_size("combat_etat"))
	label.add_theme_color_override("font_color", UiTokens.color("COMBAT_FLOTTANT_SECONDAIRE"))


## Étiquette d'un chiffre de combat : couleur selon [param kind] (IVOIRE, OR plus grand si critique,
## PV_HAUT pour un soin, IVOIRE_DOUX pour un mot), contour de nuit.
static func make_label(text: String, kind: String) -> Label:
	var l := UiStyle.label(text, "titre", "combat_chiffre")
	var colors := {"degats": "IVOIRE", "critique": "OR", "soin": "PV_HAUT", "mot": "IVOIRE_DOUX",
		"faiblesse": "OR"}
	l.add_theme_color_override("font_color", UiTokens.color(colors.get(kind, "IVOIRE")))
	l.add_theme_color_override("font_outline_color", UiTokens.color("NUIT_FORTE"))
	l.add_theme_constant_override("outline_size", int(UiTokens.size("combat_titre_contour")))
	if kind == "critique":
		l.add_theme_font_size_override("font_size", int(UiTokens.font_size("combat_chiffre") * 1.4))
	return l
