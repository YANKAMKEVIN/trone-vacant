class_name BattleHealth
extends RefCounted
## PV persistants : seuls les membres présents dans l'équipe sont concernés.


static func restore(battle: Battle, party: PartyState) -> void:
	for c in battle.side_of(Combatant.ALLY, true):
		var hp: Variant = party.member_value(c.base_id, "pv")
		if hp is int:
			c.hp = clampi(hp, 0, c.max_hp)


static func settle(party: PartyState, results: Dictionary) -> void:
	# Une défaite réelle restaure le dernier point de sauvegarde, sans toucher la partie.
	if results.get("resultat", "") == "defaite" and not results.get("entrainement", false):
		return
	for c: Dictionary in results.get("equipe", []):
		var hp := maxi(1, int(c.pv)) if results.get("entrainement", false) else int(c.pv)
		party.set_member_value(str(c.id), "pv", hp)
