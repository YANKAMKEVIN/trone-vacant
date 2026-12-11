class_name BotJourney
extends RefCounted
## Parcours du bot sur plusieurs lieux (`data/bot/<id>.json` avec « etapes ») : une étape
## ([BotRoute]) par lieu, jouées dans l'ordre ; une étape qui finit par un voyage
## (`attendre_voyage`) laisse la scène emmener Kamé au lieu suivant. Un fichier sans « etapes »
## est un parcours d'un seul lieu. Les drapeaux attendus et le délai valent pour tout le voyage.

var legs: Array[BotRoute] = []
var index: int = 0
var expect_flags: Array[String] = []
## Sac attendu à la fin (objet → nombre exact) et rangs de forge (« compagnon:arme » → rang).
var expect_bag: Dictionary = {}
var expect_ranks: Dictionary = {}
var timeout_s: float = 60.0


static func load_journey(id: String) -> BotJourney:
	return BotJourney.from_data(DataFile.load_dict("res://data/bot/%s.json" % id))


static func from_data(data: Dictionary) -> BotJourney:
	var journey := BotJourney.new()
	var steps: Array = data.get("etapes", [data])
	for step: Variant in steps:
		journey.legs.append(BotRoute.from_data(step))
	for flag: Variant in data.get("expect_flags", []):
		journey.expect_flags.append(str(flag))
	journey.timeout_s = float(data.get("timeout_s", 60.0))
	journey.expect_bag = data.get("expect_sac", {})
	journey.expect_ranks = data.get("expect_rangs", {})
	return journey


## Écarts entre la partie et le sac et les rangs attendus (vide = tout est là).
func party_problems(party: PartyState) -> Array[String]:
	var out: Array[String] = []
	for item: String in expect_bag:
		if party.count(item) != int(expect_bag[item]):
			out.append("sac : %s = %d, attendu %d" % [item, party.count(item), int(expect_bag[item])])
	for key: String in expect_ranks:
		var parts := key.split(":")
		var rank := int(party.ranks(parts[0]).get(parts[1], 0)) if parts.size() == 2 else -1
		if rank != int(expect_ranks[key]):
			out.append("rang %s = %d, attendu %d" % [key, rank, int(expect_ranks[key])])
	return out


func current() -> BotRoute:
	return legs[mini(index, legs.size() - 1)]


## Kamé est arrivé dans [param place_id] : passe à l'étape de ce lieu (rend vrai si changé).
func arrive(place_id: String) -> bool:
	for i in range(index + 1, legs.size()):
		if legs[i].place == place_id:
			index = i
			return true
	return false


## Passe à l'étape suivante si elle se joue dans [param place_id] (un voyage vers le même lieu).
func arrive_next(place_id: String) -> bool:
	if index + 1 < legs.size() and legs[index + 1].place == place_id:
		index += 1
		return true
	return false


func is_last() -> bool:
	return index >= legs.size() - 1
