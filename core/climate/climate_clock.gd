class_name ClimateClock
extends RefCounted
## Les quatre moments de la journée (Matin, Jour, Soir, Nuit). Ils ne défilent pas en temps
## réel : l'histoire fixe le moment de chaque étape, et le joueur peut « Attendre » au foyer
## jusqu'au moment suivant (décision de Kevin du 9 décembre).

var moments: Array[String] = []
var current: String = ""


func _init(moments_: Array[String], start: String = "") -> void:
	moments = moments_.duplicate()
	current = start if start in moments else (moments[0] if not moments.is_empty() else "")


## Moment qui suit [param moment] (la nuit revient au matin).
func next_of(moment: String) -> String:
	var i := moments.find(moment)
	return moments[(i + 1) % moments.size()] if i >= 0 else current


## « Attendre » au foyer : passe au moment suivant et le renvoie.
func wait() -> String:
	current = next_of(current)
	return current


## « Attendre jusqu'au… » [param target] : nombre de moments passés (0 s'il est déjà là).
func wait_until(target: String) -> int:
	if not target in moments:
		return 0
	var steps := 0
	while current != target:
		wait()
		steps += 1
	return steps


## L'histoire impose le moment d'une étape.
func set_moment(moment: String) -> bool:
	if not moment in moments:
		return false
	current = moment
	return true
