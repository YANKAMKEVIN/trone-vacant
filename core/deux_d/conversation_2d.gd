class_name Conversation2D
extends RefCounted
## Qui écoute pendant un dialogue en 2D (maquettes 1 et 3 de Codex : deux visages à l'écran, ou la
## silhouette de l'auditeur). L'auditeur est la voix précédente ; au début d'une conversation, si
## ce n'est pas Kamé qui parle, c'est Kamé [D]. Logique pure : aucun nœud.

var last: String = ""
var other: String = ""


## Note que [param who] prend la parole et rend celui qui l'écoute ("" si personne).
func hear(who: String) -> String:
	if who.is_empty():
		return ""
	if who != last:
		if not last.is_empty():
			other = last
		last = who
	if other == who:
		other = ""
	if other.is_empty() and who != "kame" and who != "kame_adulte":
		return "kame"
	return other


## La conversation est finie : la prochaine commence sans auditeur.
func reset() -> void:
	last = ""
	other = ""
