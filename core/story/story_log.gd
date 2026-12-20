class_name StoryLog
extends RefCounted
## Historique des dernières répliques (bible UI/UX : appui long de 0,6 s sur le panneau de
## dialogue → les dernières). Un locuteur vide = un choix de Kamé.

## Vingt répliques gardées [D] (dix avant : une scène un peu longue débordait).
const DEFAULT_SIZE: int = 20

var capacity: int = DEFAULT_SIZE
## Entrées {"qui": id, "texte": …}, de la plus ancienne à la plus récente.
var entries: Array[Dictionary] = []


func _init(size: int = DEFAULT_SIZE) -> void:
	capacity = maxi(1, size)


func add(speaker: String, text: String) -> void:
	if text.strip_edges().is_empty():
		return
	entries.append({"qui": speaker, "texte": text})
	while entries.size() > capacity:
		entries.pop_front()


func clear() -> void:
	entries.clear()
