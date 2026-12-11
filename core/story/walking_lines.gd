class_name WalkingLines
extends RefCounted
## Répliques en marchant (voie C, lot C4) : une phrase courte, dite par Kamé ou un compagnon quand
## il passe près d'un endroit de la route, en sous-titre, sans arrêter le joueur. Lues dans la
## section « en_marchant » des fichiers de déclencheurs du lieu ([StoryCatalog]) :
## {"id", "position": [x, z], "rayon", "dit", "texte", "si", "duree"}. Chacune n'est dite qu'une
## fois par partie (drapeau « dit.<id> »). Logique pure : laquelle dire, et combien de temps.

const SAID_PREFIX: String = "dit."
## Durée d'affichage par défaut, et par caractère au-delà de 40 [D].
const BASE_DURATION: float = 3.5
const PER_CHAR: float = 0.045


static func for_place(place: String) -> Array[Dictionary]:
	return StoryCatalog.walking_lines(place)


## Réplique à dire quand Kamé est en [param at] : la première dont le rayon le contient, dont la
## condition tient et qui n'a pas encore été dite ; vide sinon.
static func next_line(lines: Array[Dictionary], at: Vector2, flags: Dictionary) -> Dictionary:
	for line in lines:
		if flags.get(said_flag(String(line.get("id", ""))), false):
			continue
		var spot: Array = line.get("position", [0, 0])
		if at.distance_to(Vector2(float(spot[0]), float(spot[1]))) > float(line.get("rayon", 3.0)):
			continue
		if StoryScene.holds(String(line.get("si", "")), flags):
			return line
	return {}


static func said_flag(id: String) -> String:
	return SAID_PREFIX + id


## Temps d'affichage : donné par la réplique, sinon selon sa longueur.
static func duration(line: Dictionary) -> float:
	if line.has("duree"):
		return float(line.duree)
	return BASE_DURATION + maxf(0.0, String(line.get("texte", "")).length() - 40) * PER_CHAR
