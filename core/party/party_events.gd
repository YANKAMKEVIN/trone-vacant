class_name PartyEvents
extends RefCounted
## Événements de récit qui changent l'équipe (chapitre 2 : Tidiane, Éla et Boué) :
##   {"evenement": "rejoint", "combattant": "<id>", "niveau_relatif": -2}
##       le compagnon entre dans l'équipe (actif s'il reste une place, sinon en réserve), au
##       niveau du chef plus [code]niveau_relatif[/code] (absent : le niveau de son profil) ;
##       avec "actif": true, il prend la place du dernier compagnon actif, qui passe en réserve
##       (Tamo au chapitre 10, dossier 10, 5.3) ;
##   {"evenement": "quitte", "combattant": "<id>"}   il quitte l'équipe (jamais le chef) ;
##   {"evenement": "experience", "combattants": ["<id>", …], "xp": <n>}
##       expérience donnée à ces compagnons seulement (une leçon, une quête), sans rattrapage ;
##   {"evenement": "objet", "objet": "<id>", "quantite": 2}   objets mis au sac (une quête
##       d'habitant), dans la limite du sac ;
##   {"evenement": "cauris", "montant": <n>}   des Cauris donnés ;
##   {"evenement": "repos"}   toute l'équipe retrouve ses PV (une nuit au foyer, un remède).
## Logique pure : la scène sauvegarde à sa fin, comme pour tout drapeau.

const EVENTS: Array[String] = ["rejoint", "quitte", "experience", "objet", "cauris", "repos"]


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
			if bool(step.get("actif", false)) and not party.active.has(id) and party.active.size() > 1:
				party.swap(id, party.active.back())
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
		"objet":
			return party.add_item(str(step.get("objet", "")), int(step.get("quantite", 1))) > 0
		"repos":
			for id: String in party.members.keys():
				party.heal_full(id)
			return true
		"cauris":
			var amount := int(step.get("montant", 0))
			if amount <= 0:
				return false
			party.add_cauris(amount)
			return true
	return false
