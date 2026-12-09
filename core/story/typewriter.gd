class_name Typewriter
extends RefCounted
## Texte qui s'écrit à vitesse fixe (bible UI/UX : 45 caractères par seconde [D]). Toucher
## achève la ligne ; toucher de nouveau passe à la suite. Logique pure.

var speed: float = 45.0
var total: int = 0
var _elapsed: float = 0.0
var _done: bool = false


func _init(chars_per_second: float = 45.0) -> void:
	speed = maxf(1.0, chars_per_second)


func restart(character_count: int) -> void:
	total = maxi(0, character_count)
	_elapsed = 0.0
	_done = total == 0


func step(delta: float) -> void:
	if _done:
		return
	_elapsed += maxf(0.0, delta)
	if visible() >= total:
		_done = true


## Caractères visibles.
func visible() -> int:
	return total if _done else mini(total, int(floor(_elapsed * speed)))


func is_done() -> bool:
	return _done


## Toucher : rend vrai si la ligne était déjà finie (on peut passer à la suite), sinon l'achève.
func tap() -> bool:
	if _done:
		return true
	_done = true
	return false
