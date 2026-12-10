class_name PartyEvents
extends RefCounted
## Événements de récit qui changent l'équipe (chapitre 2 : Tidiane, Éla et Boué) :
##   {"evenement": "rejoint", "combattant": "<id>", "niveau_relatif": -2}
##       le compagnon entre dans l'équipe (actif s'il reste une place, sinon en réserve), au
##       niveau du chef plus [code]niveau_relatif[/code] (absent : le niveau de son profil) ;
##   {"evenement": "quitte", "combattant": "<id>"}   il quitte l'équipe (jamais le chef) ;
##   {"evenement": "experience", "combattants": ["<id>", …], "xp": <n>}
##       expérience donnée à ces compagnons seulement (une leçon, une quête), sans rattrapage.
## Logique pure : la scène sauvegarde à sa fin, comme pour tout drapeau.

const EVENTS: Array[String] = ["rejoint", "quitte", "experience"]


static func handles(event: String) -> bool:
	return event in EVENTS


## Applique [param step] à [param party] ; faux si rien n'a changé.
static func apply(party: PartyState, event: String, step: Dictionary,
		progress: PartyProgress = null) -> bool:
	if party == null:
		return false
	var rules := progress if progress != null else PartyProgress.new()
	match event:
		"rejoint":
			var id := str(step.get("combattant", ""))
			if not rules.fighters.has(id) or not party.add_member(id):
				return false
			if step.has("niveau_relatif"):
				var level := maxi(1, rules.level(party, PartyState.leader()) + int(step["niveau_relatif"]))
				party.set_member_value(id, "xp", rules.rules.xp_for(level))
			return true
		"quitte":
			var id := str(step.get("combattant", ""))
			if id == PartyState.leader() or not party.has_member(id):
				return false
			party.active.erase(id)
			party.reserve.erase(id)
			party.members.erase(id)
			return true
		"experience":
			var amount := int(step.get("xp", 0))
			var changed := false
			for id: Variant in step.get("combattants", []):
				if amount > 0 and party.has_member(str(id)):
					party.set_member_value(str(id), "xp", rules.xp(party, str(id)) + amount)
					changed = true
			return changed
	return false
