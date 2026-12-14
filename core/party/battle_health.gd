class_name BattleHealth
extends RefCounted
## PV persistants : seuls les membres présents dans l'équipe sont concernés.


static func restore(battle: Battle, party: PartyState) -> void:
	# Les exercices sont explicitement sans conséquence sur la santé de la partie.
	if battle.moments.training:
		return
	for c in battle.side_of(Combatant.ALLY, true):
		var hp: Variant = party.member_value(c.base_id, "pv")
		if hp is int:
			c.hp = clampi(hp, 0, c.max_hp)


static func settle(party: PartyState, results: Dictionary) -> void:
	# Mode histoire : la défaite rend la main sur place ; l'équipe garde ses PV d'avant le combat,
	# remontés à `pv_min_retour` au moins ([BattleDifficulty]).
	if BattleDifficulty.resumes_after(results):
		_lift(party, results, BattleDifficulty.hp_floor(String(results.get("difficulte", ""))))
		return
	# Une défaite réelle restaure le dernier point de sauvegarde, sans toucher la partie.
	if results.get("entrainement", false) or results.get("resultat", "") == "defaite":
		return
	for c: Dictionary in results.get("equipe", []):
		party.set_member_value(str(c.id), "pv", int(c.pv))


static func _lift(party: PartyState, results: Dictionary, part: float) -> void:
	for c: Dictionary in results.get("equipe", []):
		var id := str(c.id)
		if not party.has_member(id):
			continue
		var top := maxi(1, int(c.get("pv_max", 1)))
		var stored: Variant = party.member_value(id, "pv")
		var before := top if stored == null else clampi(int(stored), 0, top)
		var lifted := maxi(before, ceili(top * part))
		if stored != null or lifted < top:
			party.set_member_value(id, "pv", lifted)
