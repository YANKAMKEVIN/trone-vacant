class_name BattleChoreography
extends RefCounted
## Recale les gestes qui portent le contact sur un même impact, sans modifier les données.
## contacts : index du temps d'origine → durée du geste jusqu'au contact, à vitesse ×1.


static func align(source: Array, contacts: Dictionary, maximum: float) -> Array[Dictionary]:
	var impact := INF
	var last := 0.0
	for beat: Dictionary in source:
		last = maxf(last, float(beat.a))
		if beat.get("impact", false):
			impact = minf(impact, float(beat.a))
	var out: Array[Dictionary] = []
	if is_inf(impact) or contacts.is_empty():
		for beat: Dictionary in source:
			out.append(beat.duplicate(true))
		return out
	var contact := impact
	for index: int in contacts:
		contact = maxf(contact, float(source[index].a) + float(contacts[index]))
	# Le corps garde sa vitesse. Seuls les temps de récupération après l'impact se resserrent.
	var tail := last - impact
	var room := maxf(0.0, maximum - contact)
	var factor := minf(1.0, room / tail) if tail > 0.0 else 1.0
	for index in source.size():
		var beat: Dictionary = source[index].duplicate(true)
		var at := float(beat.a)
		if at >= impact:
			beat.a = contact + (at - impact) * factor
		if contacts.has(index) and beat.has("geste"):
			out.append({"a": contact - float(contacts[index]),
				"qui": beat.get("qui", "acteur"), "geste": beat.geste})
			beat.erase("geste")
			if beat.size() <= 2:  # le temps ne portait que le geste déplacé
				continue
		out.append(beat)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.a) < float(b.a))
	return out
