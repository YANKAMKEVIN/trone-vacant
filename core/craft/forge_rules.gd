class_name ForgeRules
extends RefCounted
## Rangs d'arme à la forge (dossier des systèmes v0 : cinq rangs par arme, chaque province en
## forge un). Le rang est gardé par compagnon et par arme dans la partie
## (`party.membres.<id>.rangs`, sauvegarde v5) ; une forge ne monte une arme que jusqu'à son
## propre rang. Logique pure sur [PartyState].

var catalog: CraftCatalog


func _init(catalog_: CraftCatalog = null) -> void:
	catalog = catalog_ if catalog_ != null else CraftCatalog.shared()


func rank(party: PartyState, member: String, weapon: String) -> int:
	return int(party.ranks(member).get(weapon, 0))


## Coût du rang suivant de [param weapon] ({} si l'arme est au plus haut).
func next_cost(party: PartyState, member: String, weapon: String) -> Dictionary:
	return catalog.rank_cost(rank(party, member, weapon) + 1)


## Raison du refus ("" = possible) : « inconnu » (compagnon ou arme), « fini » (rang 5),
## « forge » (cette forge ne va pas plus haut), « manque » (objets), « cauris ».
func reason(party: PartyState, member: String, weapon: String, forge_rank: int) -> String:
	if not party.has_member(member) or weapon.is_empty():
		return "inconnu"
	var next := rank(party, member, weapon) + 1
	if next > catalog.max_rank():
		return "fini"
	if next > forge_rank:
		return "forge"
	var cost := catalog.rank_cost(next)
	for item: String in cost.demande:
		if party.count(item) < int(cost.demande[item]):
			return "manque"
	if party.cauris < int(cost.cauris):
		return "cauris"
	return ""


## Objets qui manquent pour le rang suivant (objet → nombre).
func missing(party: PartyState, member: String, weapon: String) -> Dictionary:
	var out := {}
	var cost := next_cost(party, member, weapon)
	var needs: Dictionary = cost.get("demande", {})
	for item: String in needs:
		var lack := int(needs[item]) - party.count(item)
		if lack > 0:
			out[item] = lack
	return out


## Forge le rang suivant ; rend le nouveau rang, ou 0 si c'est refusé (rien ne change).
func upgrade(party: PartyState, member: String, weapon: String, forge_rank: int) -> int:
	if not reason(party, member, weapon, forge_rank).is_empty():
		return 0
	var next := rank(party, member, weapon) + 1
	var cost := catalog.rank_cost(next)
	for item: String in cost.demande:
		party.remove_item(item, int(cost.demande[item]))
	party.spend_cauris(int(cost.cauris))
	party.set_rank(member, weapon, next)
	return next


## Rangs de toute l'équipe pour le combat : compagnon → {arme: rang} (sans les rangs nuls).
static func team_ranks(party: PartyState) -> Dictionary:
	var out := {}
	if party == null:
		return out
	for id: String in party.members:
		var r := party.ranks(id)
		if not r.is_empty():
			out[id] = r
	return out


## Armes qu'on peut porter à la forge : {membre, arme} pour chaque compagnon de l'équipe (actifs
## puis réserve) et chaque arme de son profil que l'histoire a ouverte ([Unlocks]).
static func weapons(party: PartyState, flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var locked := Unlocks.locked(flags)
	var fighters := BattleCatalog.shared().fighters
	for id: String in party.active + party.reserve:
		for weapon: Variant in (fighters.get(id, {}) as Dictionary).get("armes", []):
			if weapon is String and not locked.has("arme." + str(weapon)):
				out.append({"membre": id, "arme": weapon})
	return out
