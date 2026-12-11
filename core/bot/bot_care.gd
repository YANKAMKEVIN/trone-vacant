class_name BotCare
extends RefCounted
## Le bot utilise les soins du sac entre les combats, comme le joueur dans les menus.
## Aucun PV offert : seuls les objets possédés et utilisables hors combat sont consommés.


static func heal(party: PartyState, flags: Dictionary) -> bool:
	if Unlocks.locked(flags).has("objets"):
		return false
	var changed := false
	for member in party.active:
		for item: String in party.bag.keys():
			if not BagModel.usable_outside(item):
				continue
			while party.count(item) > 0 and TeamModel.pv(party, member) < TeamModel.max_pv(member, party):
				if not BagModel.use(party, item, member).get("ok", false):
					break
				changed = true
	return changed
