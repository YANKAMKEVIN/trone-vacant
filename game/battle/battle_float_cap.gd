class_name BattleFloatCap
extends RefCounted
## Point 73 : dégâts et mots flottants sans accumulation gênante. Avant chaque nouveau chiffre,
## les plus anciens s'effacent vite dès qu'un combattant en porte plus de « par_combattant », ou
## l'écran plus de « total » : une salve de coups ou un coup de zone ne recouvre plus la scène
## d'une colonne de chiffres. Un chiffre retiré ne compte plus pour l'empilement ni pour
## l'écartement des suivants. Réglages [D] : `presentation.json` → « chiffres_flottants ».

const OWNER := &"float_owner"
const RETIRED := &"float_retire"


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("chiffres_flottants", {})


static func live(layer: Node) -> Array[Node]:
	var out: Array[Node] = []
	for n in layer.get_children():
		if not bool(n.get_meta(RETIRED, false)) and not n.is_queued_for_deletion():
			out.append(n)
	return out


## Fait de la place pour un chiffre de [param uid] ; rend les uid dont un chiffre a été retiré
## (pour que le HUD décompte leur empilement).
static func trim(layer: Node, uid: String, speed: float = 1.0) -> Array[String]:
	var spec := settings()
	var retired: Array[String] = []
	if not bool(spec.get("actif", true)):
		return retired
	var per := int(spec.get("par_combattant", 3))
	var total := int(spec.get("total", 8))
	var mine := live(layer).filter(func(n: Node) -> bool: return String(n.get_meta(OWNER, "")) == uid)
	while mine.size() >= per and per > 0:
		retired.append(_retire(mine.pop_front(), speed, spec))
	var all := live(layer)
	while all.size() >= total and total > 0:
		retired.append(_retire(all.pop_front(), speed, spec))
	return retired


static func _retire(n: Node, speed: float, spec: Dictionary) -> String:
	n.set_meta(RETIRED, true)
	if n is CanvasItem:
		var tw := (n as CanvasItem).create_tween()
		tw.tween_property(n, "modulate:a", 0.0, float(spec.get("effacement", 0.12)) / maxf(speed, 0.01))
	return String(n.get_meta(OWNER, ""))
