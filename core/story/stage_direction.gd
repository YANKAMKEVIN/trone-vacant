class_name StageDirection
extends RefCounted
## Didascalie : une réplique écrite tout entière entre parenthèses raconte un geste (« (Au
## campement des sauniers, une pirogue accoste.) »). Elle n'est attribuée à personne à l'écran.
## Un geste suivi de paroles (« (Il tire son couteau.) Mon père… ») reste au personnage.


static func covers(text: String) -> bool:
	var line := text.strip_edges()
	if not line.begins_with("(") or not line.ends_with(")"):
		return false
	var open := 0
	for i in line.length():
		match line[i]:
			"(":
				open += 1
			")":
				open -= 1
				if open == 0 and i < line.length() - 1:
					return false  # la parenthèse d'ouverture est fermée avant la fin
	return true
