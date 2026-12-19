class_name DefenseCueLayout
extends RefCounted
## Présentation seule : une consigne, puis les exceptions utiles sur une ligne secondaire.


static func lines(airy: bool, ground: bool, sequence: String, total: int, tell: String) -> Array[String]:
	if not airy:
		return [BattleTiming.text("sol" if ground else "defense"), sequence, tell]
	var detail: Array[String] = []
	if total > 1 and not sequence.is_empty():
		detail.append(sequence)
	var signals: Dictionary = BattleMomentum.data().get("signaux", {})
	var ordinary: Array = [signals.get("coup", ""), signals.get("chaine", ""), signals.get("sol", "")]
	if not tell.is_empty() and not tell in ordinary:
		detail.append(tell)  # feinte ou avertissement spécifique conservé
	var out: Array[String] = [BattleTiming.text("sol_court" if ground else "defense_courte")]
	if not detail.is_empty():
		out.append(" · ".join(detail))
	return out
