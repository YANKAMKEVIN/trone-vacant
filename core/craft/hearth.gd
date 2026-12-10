class_name Hearth
extends RefCounted
## Le foyer (dossier 01 et « Climats et milieux » v1) : SE REPOSER rend leurs PV à toute
## l'équipe et fait revenir la récolte ; ATTENDRE passe au moment suivant ([ClimateClock]).
## Logique pure sur [GameState].

## Repos : PV pleins pour tous, la récolte revient.
static func rest(state: GameState) -> void:
	for id: String in state.party.active + state.party.reserve:
		state.party.heal_full(id)
	Harvest.regrow(state)


## Moment qui suit [param current] (le moment affiché du lieu) ; "" sans climat.
static func next_moment(current: String) -> String:
	if current.is_empty():
		return ""
	var clock := ClimateClock.new(ClimateCatalog.shared().moments, current)
	return clock.next_of(current)


## Attendre : le moment suivant devient celui de la partie, et il est rendu ("" sans climat).
static func wait(state: GameState, current: String) -> String:
	var next := next_moment(current)
	if not next.is_empty():
		state.moment = next
	return next
