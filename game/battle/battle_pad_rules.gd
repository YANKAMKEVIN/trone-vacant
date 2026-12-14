class_name BattlePadRules
extends RefCounted
## Le combat parcouru à la manette ([PadNavigator], docs/tech/manette.md) : les plaques des
## ennemis et les cartes d'équipe ne sont des cibles que pendant le choix de la cible, et seulement
## celles qu'on peut viser ; la cible proposée y est tenue d'emblée. Hors choix, les actions.

var hud: BattleHud


func _init(hud_: BattleHud) -> void:
	hud = hud_


func pad_allows(control: Control) -> bool:
	var uid := _uid_of(control)
	if uid.is_empty():
		return true
	return not hud._pending.is_empty() and uid in hud._pending["choices"]


func pad_default(_found: Array[Control]) -> Control:
	if hud._pending.is_empty():
		return null
	var picked: Array = hud._pending.get("picked", [])
	var uid := String(picked[0]) if not picked.is_empty() else hud._proposed(hud._pending["choices"])
	return hud._plates.get(uid, hud._cards.get(uid, null)) as Control


func _uid_of(control: Control) -> String:
	for table: Dictionary in [hud._plates, hud._cards]:
		for uid: String in table:
			if table[uid] == control:
				return uid
	return ""
