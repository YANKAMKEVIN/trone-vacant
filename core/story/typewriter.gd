class_name Typewriter
extends RefCounted
## Texte qui s'écrit à vitesse fixe (bible UI/UX : 45 caractères par seconde [D]). Toucher
## achève la ligne ; toucher de nouveau passe à la suite. Logique pure.

## Pause (s) laissée après une fin de phrase (. ! ? …) et après une virgule ou un deux-points [D] :
## le texte respire comme une voix, sans ralentir la lecture.
const PAUSE_STOP: float = 0.2
const PAUSE_COMMA: float = 0.08

var speed: float = 45.0
## Vitesse choisie à 0 (« Instantanée », Réglages → Texte) : tout le texte paraît d'un coup.
var instant: bool = false
var total: int = 0
var _elapsed: float = 0.0
var _done: bool = false
## Instant où chaque caractère devient visible (vide : vitesse fixe, sans texte connu).
var _reveal: PackedFloat32Array = PackedFloat32Array()


func _init(chars_per_second: float = 45.0) -> void:
	set_speed(chars_per_second)


## Change la vitesse (caractères par seconde) ; 0 ou moins = instantané. Vaut dès le prochain [method restart].
func set_speed(chars_per_second: float) -> void:
	instant = chars_per_second <= 0.0
	speed = maxf(1.0, chars_per_second)


## Repart de zéro. Avec [param text], les ponctuations laissent une pause ; sans, vitesse fixe.
func restart(character_count: int, text: String = "") -> void:
	total = maxi(0, character_count)
	_elapsed = 0.0
	_done = total == 0 or instant
	_reveal = PackedFloat32Array()
	if text.length() == total and total > 0:
		_reveal = reveal_times(text, speed)


## Instants (s) où chaque caractère de [param text] devient visible à [param chars_per_second] :
## pause après « . ! ? … » et « , ; : » quand ils terminent un mot (pas dans « 3.5 » ni « etc.) »).
static func reveal_times(text: String, chars_per_second: float) -> PackedFloat32Array:
	var times := PackedFloat32Array()
	times.resize(text.length())
	var clock := 0.0
	for i in text.length():
		clock += 1.0 / maxf(1.0, chars_per_second)
		times[i] = clock
		var next := text[i + 1] if i + 1 < text.length() else " "
		if next != " " and next != "\n" and next != "\u00a0" and next != "\"" and next != "»":
			continue
		match text[i]:
			".", "!", "?", "…":
				clock += PAUSE_STOP
			",", ";", ":":
				clock += PAUSE_COMMA
	return times


func step(delta: float) -> void:
	if _done:
		return
	_elapsed += maxf(0.0, delta)
	if visible() >= total:
		_done = true


## Caractères visibles.
func visible() -> int:
	if _done:
		return total
	if _reveal.is_empty():
		return mini(total, int(floor(_elapsed * speed)))
	var low := 0
	var high := _reveal.size()
	while low < high:  # premier instant encore à venir = nombre de caractères déjà écrits
		var mid := (low + high) / 2
		if _reveal[mid] <= _elapsed:
			low = mid + 1
		else:
			high = mid
	return low


func is_done() -> bool:
	return _done


## Toucher : rend vrai si la ligne était déjà finie (on peut passer à la suite), sinon l'achève.
func tap() -> bool:
	if _done:
		return true
	_done = true
	return false
