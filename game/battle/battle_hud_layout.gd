class_name BattleHudLayout
extends RefCounted
## Placement de l'interface de [BattleHud] : fiches de l'équipe, actions, file des tours, bandeaux,
## et empreinte à l'écran. Découpé du HUD ; lit ses nœuds, ne garde rien.


## Place tous les éléments du [param hud] selon la taille de l'écran et le mode d'entraînement.
static func apply(hud: BattleHud) -> void:
	var m := UiTokens.size("marge_ecran")
	var band := hud._card_column.get_combined_minimum_size().y
	hud._card_column.position = Vector2(m, hud.size.y - m * 0.5 - band)
	hud.actions.dock(float(hud.stage.get("actions_anchor")) if "actions_anchor" in hud.stage else 1.0, m)
	SpearMenu2D.place(hud, band, m)
	CombatUi.reserve_team_strip(hud, band, m)
	# Retour dans la même colonne que les choix 3D, avec sa propre ligne sous la liste.
	# L'ancienne position près des fiches obligeait à traverser l'écran pour annuler.
	var back_size := hud._back.custom_minimum_size
	if not hud.stage is BattleStage2D:
		hud._back.position = Vector2(hud.size.x - m - back_size.x, hud.size.y - m - back_size.y)
		if hud._back.visible:
			var footer := back_size.y + UiTokens.size("espacement")
			hud.actions.offset_top -= footer
			hud.actions.offset_bottom -= footer
	else:
		hud._back.position = Vector2(hud._card_column.position.x + hud._card_column.get_combined_minimum_size().x
			+ UiTokens.size("espacement"), hud.size.y - m - back_size.y)
	# La liste s'arrête sous la barre du haut (vitesse, ou bandeau d'entraînement).
	var top := UiTokens.size("pratique_bandeau") if hud.practice else m * 0.4 + UiTokens.size("cible_min")
	hud.actions.list_room = hud.size.y + hud.actions.offset_bottom - top - UiTokens.size("espacement")
	hud.order_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hud.order_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hud.order_bar.offset_top = m * 0.4
	hud.order_bar.offset_left = 0
	hud.order_bar.offset_right = 0
	if hud.order_bar.airy:
		hud.order_bar.set_anchors_preset(Control.PRESET_TOP_LEFT)
		hud.order_bar.grow_horizontal = Control.GROW_DIRECTION_END
		hud.order_bar.position = Vector2(m * 0.5, m * 0.4)
	hud.prompt.size = Vector2(hud.size.x, 60)
	hud.prompt.position = Vector2(0, m * 0.4 + UiTokens.size("combat_medaillon_actif") + 12)
	if hud._hold != null:
		hud._hold.place_at(hud.size.x, hud.prompt.position.y + 56)
	if hud._speed != null:
		hud._speed.position = Vector2(hud.size.x - m - hud._speed.custom_minimum_size.x, m * 0.4)
	hud._banner.size = Vector2(hud.size.x, 120)
	hud._banner.position = Vector2(0, hud.size.y * 0.38)


## Rectangles de l'interface à l'écran (critère du lot A1 : moins d'un quart de l'écran) : la
## file, le bandeau, les actions visibles ; le cadre doré du palais n'en est pas (décor).
static func footprint(hud: BattleHud) -> Array[Rect2]:
	var out: Array[Rect2] = [hud.order_bar.get_global_rect(), hud._card_column.get_global_rect()]
	if hud.actions.visible:
		for b: Control in hud.actions.command_buttons() + [hud.actions._defend]:
			if b.visible and not b.is_queued_for_deletion():
				out.append(b.get_global_rect())
	if hud._speed != null:
		out.append(hud._speed.get_global_rect())
	return out
