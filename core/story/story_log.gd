class_name StoryLog
extends RefCounted
## Historique des dernières répliques (bible UI/UX : appui long de 0,6 s sur le panneau de
## dialogue → les dix dernières). Un locuteur vide = un choix de Kamé.

const DEFAULT_SIZE: int = 10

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
