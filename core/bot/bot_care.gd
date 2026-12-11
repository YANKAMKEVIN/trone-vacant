class_name BotCare
extends RefCounted
## Le bot utilise les soins du sac entre les combats, comme le joueur dans les menus.
## Aucun PV offert : seuls les objets possédés et utilisables hors combat sont consommés.
## Comme un joueur, il ne se soigne qu'un membre vraiment entamé (sous SEUIL de ses PV) :
## une égratignure ne coûte pas un baume, et le repos au foyer garde son rôle. [D]

const SEUIL := 0.5


static func heal(party: PartyState, flags: Dictionary) -> bool:
	if Unlocks.locked(flags).has("objets"):
		return false
	var changed := false
	for member in party.active:
		var max_pv := TeamModel.max_pv(member, party)
		if TeamModel.pv(party, member) >= max_pv * SEUIL:
			continue
		for item: String in party.bag.keys():
			if not BagModel.usable_outside(item):
				continue
			while party.count(item) > 0 and TeamModel.pv(party, member) < max_pv:
				if not BagModel.use(party, item, member).get("ok", false):
					break
				changed = true
	return changed
