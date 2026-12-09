class_name TextPager
extends RefCounted
## Coupe une réplique en lignes puis en pages (bible UI/UX : trois lignes au plus ; au-delà, la
## réplique est coupée en pages). La largeur d'un texte est mesurée par [param measure]
## (Callable(String) -> float) : la police à l'écran, ou une mesure fixe dans les tests.


## Lignes de [param text] qui tiennent dans [param max_width] ; un « \n » force un retour.
static func wrap(text: String, measure: Callable, max_width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	for paragraph in text.split("\n"):
		var line := ""
		for word in paragraph.split(" ", false):
			var candidate := word if line.is_empty() else line + " " + word
			if line.is_empty() or float(measure.call(candidate)) <= max_width:
				line = candidate
			else:
				lines.append(line)
				line = word
		lines.append(line)
	return lines


## Pages de [param lines_per_page] lignes au plus, chacune jointe par des retours à la ligne.
static func pages(lines: PackedStringArray, lines_per_page: int = 3) -> PackedStringArray:
	var result := PackedStringArray()
	var per_page := maxi(1, lines_per_page)
	var i := 0
	while i < lines.size():
		result.append("\n".join(lines.slice(i, i + per_page)))
		i += per_page
	if result.is_empty():
		result.append("")
	return result
