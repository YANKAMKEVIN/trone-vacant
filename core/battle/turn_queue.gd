class_name TurnQueue
extends RefCounted
## File des tours à la FFX (dossier des systèmes v0, « L'ordre des tours ») : chacun agit à
## son instant [member Combatant.ready_at] ; après avoir agi, il revient dans la file à
## délai = délai de base ÷ Vitesse × poids de l'action. Pas de « tour de l'équipe » : alliés et
## ennemis sont mêlés selon leur Vitesse. À égalité, l'allié passe avant, puis l'ordre du camp.

var now: float = 0.0
var _catalog: BattleCatalog
var _fighters: Array[Combatant] = []
## (Combatant) -> float : vitesse effective, posture d'équipe comprise.
var _speed_of: Callable


func _init(catalog: BattleCatalog, fighters: Array[Combatant], speed_of: Callable) -> void:
	_catalog = catalog
	_fighters = fighters
	_speed_of = speed_of


## Délai avant le prochain tour de [param c] pour une action de poids [param weight].
func delay(c: Combatant, weight: String = "normal") -> float:
	var speed: float = _speed_of.call(c)
	return _catalog.rule_f("delai_base", 1000.0) / speed * _catalog.weight(weight)


## Place de départ. [param opening] : « normal », « avantage » (les alliés d'abord, les ennemis
## repoussés) ou « embuscade » (l'inverse).
func start(opening: String) -> void:
	now = 0.0
	for c in _fighters:
		c.ready_at = delay(c) * 0.5
	if opening == "avantage":
		_put_first(Combatant.ALLY)
	elif opening == "embuscade":
		_put_first(Combatant.ENEMY)


## Prochain combattant à agir (debout et sur le terrain) ; l'horloge avance jusqu'à lui.
func pop_next() -> Combatant:
	var best: Combatant = null
	for c in _fighters:
		if c.is_fighting() and (best == null or _before(c, c.ready_at, best, best.ready_at)):
			best = c
	if best != null:
		now = maxf(now, best.ready_at)
	return best


## [param c] vient d'agir : il revient dans la file selon le poids de son action.
func after_action(c: Combatant, weight: String) -> void:
	c.ready_at = now + delay(c, weight)


## Repousse [param c] d'une part [param fraction] de son délai normal (Coup de tambour).
func push_back(c: Combatant, fraction: float) -> void:
	c.ready_at += delay(c) * fraction


## Avance [param c] d'une part [param fraction] de son délai normal (Tambour de guerre,
## rafale), sans le faire passer avant maintenant.
func pull_forward(c: Combatant, fraction: float) -> void:
	c.ready_at = maxf(now, c.ready_at - delay(c) * fraction)


## Sa vitesse change (Ralenti, Commandement) : le temps qui lui reste s'étire ou se resserre
## aussitôt, pour que le joueur voie l'effet dans la file.
func rescale(c: Combatant, old_speed: float, new_speed: float) -> void:
	if new_speed <= 0.0 or is_equal_approx(old_speed, new_speed):
		return
	var remaining := maxf(0.0, c.ready_at - now)
	c.ready_at = now + remaining * old_speed / new_speed


## Les [param count] prochains tours, dans l'ordre (un même combattant peut revenir), en
## supposant des actions normales. C'est ce que montre le bandeau du haut de l'écran.
func preview(count: int) -> Array[Combatant]:
	var times := {}
	for c in _fighters:
		if c.is_fighting():
			times[c] = c.ready_at
	var out: Array[Combatant] = []
	while out.size() < count and not times.is_empty():
		var best: Combatant = null
		for c: Combatant in times:
			if best == null or _before(c, times[c], best, times[best]):
				best = c
		out.append(best)
		times[best] = maxf(now, float(times[best])) + delay(best)
	return out


## Rang de [param c] dans la file actuelle (0 = le prochain), -1 s'il n'y est pas.
func rank(c: Combatant) -> int:
	var order := preview(_fighters.size())
	return order.find(c)


func _before(a: Combatant, ta: float, b: Combatant, tb: float) -> bool:
	if not is_equal_approx(ta, tb):
		return ta < tb
	if a.side != b.side:
		return a.side == Combatant.ALLY
	return a.slot < b.slot


## Tout le camp [param side] passe avant l'autre, qui recule en plus d'une part de son délai.
func _put_first(side: int) -> void:
	var last_first := 0.0
	var first_other := INF
	for c in _fighters:
		if c.side == side:
			c.ready_at *= 0.25
			last_first = maxf(last_first, c.ready_at)
	for c in _fighters:
		if c.side != side:
			first_other = minf(first_other, c.ready_at)
	var shift := maxf(0.0, last_first - first_other + 1.0)
	for c in _fighters:
		if c.side != side:
			c.ready_at += shift + delay(c) * _catalog.rule_f("avantage_recul", 0.5)
