class_name BattleHudPhase
extends RefCounted
## Points 69 et 75 : l'interface suit la phase du combat. Pendant qu'une action se joue (la
## sienne ou celle d'un ennemi), les fiches de l'équipe et l'ordre des tours s'effacent à demi
## (« attenuation ») pour laisser la scène au centre de l'attention ; dès que le joueur doit
## choisir, ils reviennent en entier. Les plaques ennemies restent nettes (elles portent les
## dégâts). Rien pendant l'apparition de l'interface ([BattleHudReveal]) ; mouvement réduit :
## sans fondu. Réglages [D] : `presentation.json` → « interface_phases ».

const META: StringName = &"phase_interface"


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("interface_phases", {})


static func parts(hud: BattleHud) -> Array[CanvasItem]:
	var out: Array[CanvasItem] = []
	for item: CanvasItem in [hud.order_bar, hud._card_column]:
		if item != null:
			out.append(item)
	return out


## Phase « action » (atténue) ou « choix » (rend tout) ; rend l'opacité visée.
static func set_phase(hud: BattleHud, phase: String) -> float:
	var spec := settings()
	var alpha := 1.0
	if phase == "action" and bool(spec.get("actif", true)):
		alpha = float(spec.get("attenuation", 0.6))
	if hud.order_bar != null:
		hud.order_bar.rest_alpha = alpha
	if BattleHudReveal.running(hud):
		return alpha  # l'apparition de l'interface garde la main
	cancel(hud)
	var reduced := hud.stage != null and hud.stage.reduced_motion
	var fade := float(spec.get("fondu", 0.2))
	if reduced or fade <= 0.0 or not hud.is_inside_tree():
		for item in parts(hud):
			item.modulate.a = alpha
		return alpha
	var tw := hud.create_tween().set_parallel()
	for item in parts(hud):
		tw.tween_property(item, "modulate:a", alpha, fade)
	hud.set_meta(META, tw)
	return alpha


## Arrête le fondu de phase en cours (l'apparition de l'interface prend la main).
static func cancel(hud: BattleHud) -> void:
	if not hud.has_meta(META):
		return
	var old: Tween = hud.get_meta(META)
	if old != null and old.is_valid():
		old.kill()
	hud.remove_meta(META)
