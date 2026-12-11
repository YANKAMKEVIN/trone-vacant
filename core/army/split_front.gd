class_name SplitFront
extends RefCounted
## Le front divisé de la brèche (dossier 11, section 6.3 ; décision de Kevin du 9 décembre) :
## Kamé et deux compagnons tiennent la brèche, Alma et deux compagnons montent par le fleuve,
## puis les fronts se rejoignent dans la cour. Logique pure sur l'équipe commune :
##   [method split] range l'équipe complète dans [constant SAVED] (une seule fois) et ne garde
##   actifs que le héros du front et ses compagnons ; le héros du front mène (il est joué) ;
##   [method rejoin] rend l'équipe d'avant à Kamé (sans ceux qui l'ont quittée entre-temps).
## Tant que [constant FLAG] est posé, [HeroSwitch] ne refait pas l'équipe commune.

const FLAG: String = "front.heros"
const SAVED: String = "front.equipe"
const KAME: String = "kame"
const ALMA: String = "sika"


static func active(flags: Dictionary) -> bool:
	return flags.has(FLAG)


## Partage l'équipe : [param hero] (kame | sika) et [param companions] compagnons ; [param with]
## : des combattants à joindre en plus s'ils sont dans l'équipe (Bakary, rallié). Les compagnons
## de Kamé sont les premiers actifs ; ceux d'Alma, les suivants (actifs, puis réserve).
static func split(party: PartyState, flags: Dictionary, hero: String, companions: int,
		with: Array = []) -> bool:
	if not party.has_member(hero):
		return false
	if not flags.has(SAVED):
		flags[SAVED] = ",".join(party.active + ["|"] + party.reserve)
	var order := _saved_order(flags)
	var taken: Array[String] = []
	var others: Array[String] = []
	for id in order:
		if id != KAME and id != ALMA and party.has_member(id) and not id in with:
			others.append(id)
	if hero == ALMA:
		taken.assign(others.slice(0, companions))
		others = others.slice(companions)
	var team: Array[String] = [hero]
	for id in others.slice(0, companions):
		team.append(id)
	for id: Variant in with:
		if party.has_member(str(id)) and not str(id) in team:
			team.append(str(id))
	_apply(party, team)
	party.chief = hero
	flags[FLAG] = hero
	return true


## Rend l'équipe d'avant le partage, Kamé en tête ; faux s'il n'y avait pas de partage.
static func rejoin(party: PartyState, flags: Dictionary) -> bool:
	if not flags.has(SAVED):
		flags.erase(FLAG)
		return false
	var parts := str(flags[SAVED]).split("|")
	var active_ids: Array[String] = []
	var reserve_ids: Array[String] = []
	for id in str(parts[0]).split(",", false):
		if party.has_member(id):
			active_ids.append(id)
	if parts.size() > 1:
		for id in str(parts[1]).split(",", false):
			if party.has_member(id):
				reserve_ids.append(id)
	for id: String in party.members:
		if not id in active_ids and not id in reserve_ids:
			reserve_ids.append(id)
	party.chief = KAME
	party.active = active_ids
	party.reserve = reserve_ids
	if not party.active.has(KAME):
		party.reserve.erase(KAME)
		party.active.push_front(KAME)
	while party.active.size() > PartyState.active_max():
		party.reserve.push_front(party.active.pop_back())
	flags.erase(FLAG)
	flags.erase(SAVED)
	return true


static func _saved_order(flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id in str(flags.get(SAVED, "")).replace("|", "").split(",", false):
		out.append(id)
	return out


static func _apply(party: PartyState, team: Array[String]) -> void:
	var rest: Array[String] = []
	for id in party.active + party.reserve:
		if not id in team:
			rest.append(id)
	party.active = team.slice(0, PartyState.active_max())
	party.reserve = rest
