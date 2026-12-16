class_name SpearMenu2D
extends RefCounted
## La colonne du duo rapproché occupe un intervalle libre, au-dessus des cartes d'équipe.


static func place(hud: BattleHud, band: float, margin: float) -> void:
	if not hud.stage is BattleStage2D:
		return
	if not hud.battle.fighters.any(func(c: Combatant) -> bool:
		return SpearDuel2D.enabled(hud.stage, c.uid)):
		return
	var blocked: Array[Vector2] = []
	var width := hud.size.x
	for c in hud.battle.fighters:
		var f := hud.stage.figure(c.uid)
		if f == null or not f.visible or not c.active:
			continue
		var foot := hud.stage.camera.unproject_position(f.global_position)
		var head := hud.stage.camera.unproject_position(f.global_position
			+ Vector3.UP * float(f.get_meta("taille", 1.6)))
		var half := absf(foot.y - head.y) * float(SpearReference2D.data().marge_corps_menu)
		blocked.append(Vector2(foot.x - half - margin * 0.25, foot.x + half + margin * 0.25))
	blocked.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var panel := hud.actions.get_combined_minimum_size().x
	var best := Vector2(INF, INF)
	var start := margin
	for interval in blocked + [Vector2(width - margin, width)]:
		if interval.x - start >= panel:
			var center := clampf(width * 0.5, start + panel * 0.5, interval.x - panel * 0.5)
			var score := absf(center - width * 0.5)
			if score < best.y:
				best = Vector2(center, score)
		start = maxf(start, interval.y)
	if best.x < INF:
		hud.actions.dock(best.x / width, margin)
	# Le choix d'une action ne couvre jamais les cartes de l'équipe.
	hud.actions.offset_top -= band + margin
	hud.actions.offset_bottom -= band + margin
