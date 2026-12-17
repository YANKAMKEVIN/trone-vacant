class_name SpearMenu2D
extends RefCounted
## Commandes à droite ; le cadrage initial réserve cette colonne, sans déplacer les racines.


static func place(hud: BattleHud, band: float, margin: float) -> void:
	if not hud.stage is BattleStage2D:
		return
	hud.actions.dock(1.0, margin)
	hud.actions.offset_top -= band + margin
	hud.actions.offset_bottom -= band + margin
	var panel := maxf(hud.actions.get_combined_minimum_size().x, UiTokens.size("combat_liste_largeur"))
	var key := "%s:%s" % [hud.size, panel]
	if str(hud.stage.get_meta("cadre_commandes", "")) == key:
		return
	_fit(hud, panel, margin)
	hud.stage.rest_offset = hud.stage.camera.h_offset if hud.stage.camera != null else 0.0
	hud.stage.set_meta("cadre_commandes", key)


static func _fit(hud: BattleHud, panel: float, margin: float) -> void:
	var stage := hud.stage as BattleStage2D
	var camera := stage.camera
	if camera == null or hud.size.x <= panel + 3.0 * margin:
		return
	camera.fov = stage.camera_fov
	camera.h_offset = 0.0
	var left := margin
	var right := hud.size.x - panel - margin * 1.5
	var bodies: Array[Sprite3D] = []
	for c in hud.battle.fighters:
		var figure := stage.figure(c.uid)
		if figure != null and figure.visible and c.active:
			var sprite := figure.get_node_or_null("Peint") as Sprite3D
			if sprite != null:
				bodies.append(sprite)
	if bodies.is_empty():
		return
	# Garde et listes partagent le même espace réservé. Le cadre reste fixe pendant l'attaque.
	for step in 4:
		var bounds := Painted2D.screen_rect(bodies[0], camera)
		for body in bodies.slice(1):
			bounds = bounds.merge(Painted2D.screen_rect(body, camera))
		var ratio := bounds.size.x / maxf(right - left, 1.0)
		if ratio > 1.0:
			camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(camera.fov) * 0.5) * ratio * 1.01))
		var low := -INF
		var high := INF
		for body in bodies:
			var rect := Painted2D.screen_rect(body, camera)
			var origin := camera.unproject_position(body.global_position)
			var unit := camera.unproject_position(body.global_position + camera.global_basis.x)
			var pixels := maxf(unit.x - origin.x, 0.001)
			low = maxf(low, (rect.end.x - right) / pixels)
			high = minf(high, (rect.position.x - left) / pixels)
		if low <= high:
			camera.h_offset += clampf(0.0, low, high)
		else:
			camera.fov = minf(100.0, camera.fov + 2.0)
