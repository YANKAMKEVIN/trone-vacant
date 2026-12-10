class_name BattleBag
extends RefCounted
## Les objets d'un combat : ceux que la rencontre prête (`objets` de `rencontres.json`, rendus à
## la fin) et ceux du sac de la partie que le combat connaît (soins, torches…). Les objets prêtés
## partent en premier ; ce qui a été pris dans le sac en est retiré à la fin ([method settle]).

## Objets du combat : objet → nombre (prêtés + sac).
static func merge(loaned: Dictionary, party: PartyState, catalog: BattleCatalog) -> Dictionary:
	var out := loaned.duplicate()
	if party == null:
		return out
	for item: String in party.bag:
		if catalog.items.has(item):
			out[item] = int(out.get(item, 0)) + party.count(item)
	return out


## Retire du sac ce que le combat y a pris ; rend objet → nombre retiré.
static func settle(party: PartyState, loaned: Dictionary, remaining: Dictionary,
		catalog: BattleCatalog) -> Dictionary:
	var taken := {}
	if party == null:
		return taken
	var start := merge(loaned, party, catalog)
	for item: String in start:
		var used := int(start[item]) - int(remaining.get(item, 0))
		var from_bag := mini(maxi(0, used - int(loaned.get(item, 0))), party.count(item))
		if from_bag > 0:
			party.remove_item(item, from_bag)
			taken[item] = from_bag
	return taken
