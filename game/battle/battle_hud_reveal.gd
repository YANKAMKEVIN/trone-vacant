class_name BattleHudReveal
extends RefCounted
## Point 78 : à l'entrée en combat, l'interface apparaît par étapes (ordre des tours, plaques
## ennemies, fiches de l'équipe) au lieu de surgir d'un bloc. Chaque groupe vient en fondu,
## « decalage » secondes après le précédent ; les positions restent celles de la mise en page
## (aucun glissement qui la contredirait). Mouvements réduits : tout est posé d'emblée. Réglages [D] : `presentation.json` → « interface_entree ».


const META: StringName = &"apparition_interface"


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("interface_entree", {})


## Groupes révélés, dans l'ordre.
static func groups(hud: BattleHud) -> Array[CanvasItem]:
	var out: Array[CanvasItem] = []
	for item: CanvasItem in [hud.order_bar, hud._plate_layer, hud._card_column]:
		if item != null:
			out.append(item)
	return out


## Lance l'apparition ; rend la durée totale (s, vitesse comptée), 0 si rien n'est animé.
static func play(hud: BattleHud) -> float:
	BattleHudPhase.cancel(hud)  # sinon deux fondus se disputent les mêmes opacités
	var data := settings()
	var items := groups(hud)
	if hud.stage == null or hud.stage.reduced_motion or not bool(data.get("actif", true)):
		for item in items:
			item.modulate.a = 1.0
		return 0.0
	var speed := maxf(hud.stage.speed, 0.01)
	var fade := float(data.get("fondu", 0.3)) / speed
	var step := float(data.get("decalage", 0.12)) / speed
	var total := 0.0
	var tweens: Array[Tween] = []
	for i in items.size():
		var item := items[i]
		item.modulate.a = 0.0
		var t := hud.create_tween()
		t.tween_property(item, "modulate:a", 1.0, fade).set_delay(step * i) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tweens.append(t)
		total = step * i + fade
	hud.set_meta(META, tweens)
	return total


## Vrai tant que l'apparition se joue encore.
static func running(hud: BattleHud) -> bool:
	if not hud.has_meta(META):
		return false
	return (hud.get_meta(META) as Array).any(func(t: Tween) -> bool: return t != null and t.is_valid())


## Termine l'apparition sur-le-champ (une réaction de défense prend la main sur les opacités).
static func settle(hud: BattleHud) -> void:
	if not hud.has_meta(META):
		return
	var cut := running(hud)
	for t: Tween in hud.get_meta(META):
		if t != null and t.is_valid():
			t.kill()
	hud.remove_meta(META)
	if not cut:
		return  # déjà finie : la phase du combat règle les opacités
	for item in groups(hud):
		item.modulate.a = 1.0
