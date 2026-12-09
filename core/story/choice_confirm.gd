class_name ChoiceConfirm
extends RefCounted
## Règle de validation des choix (bible UI/UX) : aucun choix n'est validé d'un seul toucher
## accidentel. Le premier toucher allume la carte ; un second toucher sur la même carte valide.
## Pour un choix qui ne compte pas pour un serment, le premier toucher suffit : il valide seul
## après [member delay] secondes (300 ms [D]). Pour un serment, le double toucher est obligatoire.

var delay: float = 0.3
var oath: bool = false
## Carte allumée (-1 = aucune).
var lit: int = -1
## Carte validée (-1 = pas encore).
var chosen: int = -1
var _since_lit: float = 0.0


func _init(is_oath: bool = false, confirm_delay: float = 0.3) -> void:
	oath = is_oath
	delay = maxf(0.0, confirm_delay)


## Toucher sur la carte [param option] ; rend la carte validée ou -1.
func tap(option: int) -> int:
	if chosen != -1 or option < 0:
		return chosen
	if option == lit:
		chosen = option
	else:
		lit = option
		_since_lit = 0.0
	return chosen


## Temps qui passe ; rend la carte validée ou -1.
func step(delta: float) -> int:
	if chosen != -1 or lit == -1 or oath:
		return chosen
	_since_lit += maxf(0.0, delta)
	if _since_lit >= delay:
		chosen = lit
	return chosen
