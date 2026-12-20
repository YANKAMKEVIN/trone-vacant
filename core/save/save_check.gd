class_name SaveCheck
extends RefCounted
## Contrôle d'un aller-retour de sauvegarde : ce qui a été écrit puis relu du disque doit être
## exactement l'état de la partie. Sert au bot 2D (à chaque sauvegarde de chaque chapitre) et aux
## tests de reprise. Classe pure, sans disque.

## Écart toléré sur la position (mètres du récit, flottants relus du JSON).
const POSITION_TOLERANCE: float = 0.001


## Clés de premier niveau qui diffèrent entre [param live] (état en mémoire, [method GameState.to_dict])
## et [param reread] (état relu du disque). Vide : la reprise est identique. La position est comparée
## avec une tolérance, le reste à l'identique après normalisation JSON.
static func differences(live: Dictionary, reread: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var a := SaveEnvelope.normalize(live)
	var b := SaveEnvelope.normalize(reread)
	var keys := {}
	for key: Variant in a:
		keys[key] = true
	for key: Variant in b:
		keys[key] = true
	for key: Variant in keys:
		if key == "position":
			if not _same_position(a.get(key), b.get(key)):
				out.append(str(key))
		elif SaveEnvelope.canonical({"v": a.get(key)}) != SaveEnvelope.canonical({"v": b.get(key)}):
			out.append(str(key))
	out.sort()
	return out


static func _same_position(left: Variant, right: Variant) -> bool:
	if not (left is Array and right is Array) or (left as Array).size() != 3 or (right as Array).size() != 3:
		return false
	for i in 3:
		if absf(float(left[i]) - float(right[i])) > POSITION_TOLERANCE:
			return false
	return true
