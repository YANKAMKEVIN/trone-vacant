class_name Conversation2D
extends RefCounted
## Qui écoute pendant un dialogue en 2D (maquettes 1 et 3 de Codex : deux visages à l'écran, ou la
## silhouette de l'auditeur). L'auditeur est la voix précédente ; au début d'une conversation, si
## ce n'est pas Kamé qui parle, c'est la première autre voix de la scène (Kamé sans scène connue) [D]. Logique pure : aucun nœud.

var last: String = ""
var other: String = ""
## Les voix de la scène en cours, dans l'ordre où elles parlent (vide : inconnues).
var cast: Array[String] = []


## Pose les voix de la scène : le premier auditeur est la première autre voix de la scène, jamais
## Kamé d'office (retour de Kevin : Ndoumbé parlait à Essomba devant le visage de Kamé).
func set_cast(voices: Array[String]) -> void:
	cast = voices
	reset()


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
	if other.is_empty():
		for voice in cast:
			if voice != who:
				return voice
		if cast.is_empty() and who != "kame" and who != "kame_adulte":
			return "kame"
	return other


## La conversation est finie : la prochaine commence sans auditeur.
func reset() -> void:
	last = ""
	other = ""
