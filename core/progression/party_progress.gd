class_name PartyProgress
extends RefCounted
## Expérience et niveaux des compagnons d'une partie ([PartyState]), d'après [Progression] et
## les profils de `combattants.json`. Logique pure.
##
## Une expérience absente vaut celle du niveau du profil (le niveau de départ du personnage).
## Toute l'équipe, actifs et réserve, gagne la même expérience (dossier des systèmes v0).

var rules: Progression
var fighters: Dictionary


func _init(rules_: Progression = null, fighters_: Dictionary = {}) -> void:
	rules = rules_ if rules_ != null else Progression.shared()
	fighters = fighters_ if not fighters_.is_empty() else BattleCatalog.shared().fighters


func xp(party: PartyState, id: String) -> int:
	var stored: Variant = party.member_value(id, "xp")
	if stored is int:
		return stored
	return rules.xp_for(int((fighters.get(id, {}) as Dictionary).get("niveau", 1)))


func level(party: PartyState, id: String) -> int:
	return rules.level_of(xp(party, id))


## Niveaux de toute l'équipe (id → niveau), pour [method Battle.create].
func levels(party: PartyState) -> Dictionary:
	var out := {}
	for id in party.active + party.reserve:
		out[id] = level(party, id)
	return out


## Donne [param amount] d'expérience à toute l'équipe au chapitre [param chapter] (rattrapage
## compris). Rend une ligne par compagnon : {id, gain, avant, apres, stats} ; `stats` = gain
## de chaque caractéristique quand le niveau monte, sinon {}.
func award(party: PartyState, amount: int, chapter: int) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if amount <= 0:
		return lines
	for id in party.active + party.reserve:
		var before := xp(party, id)
		var gained := rules.gain(before, amount, chapter)
		var after := before + gained
		party.set_member_value(id, "xp", after)
		var from := rules.level_of(before)
		var to := rules.level_of(after)
		var line := {"id": id, "gain": gained, "avant": from, "apres": to, "stats": {}}
		if to > from:
			line["stats"] = _stat_gains(id, from, to)
		lines.append(line)
	return lines


func _stat_gains(id: String, from: int, to: int) -> Dictionary:
	var profile: Dictionary = fighters.get(id, {})
	var low := Combatant.grown_stats(profile, from)
	var high := Combatant.grown_stats(profile, to)
	var out := {}
	for key: String in high:
		var delta := int(high[key]) - int(low.get(key, 0))
		if delta != 0:
			out[key] = delta
	return out


## Monte chaque compagnon au moins au niveau [param level] (gain fixe d'une ellipse, dossier 02 :
## « 7 au saut de 7 ans ») ; un compagnon déjà plus haut ne change pas.
func raise_to(party: PartyState, level: int) -> void:
	var floor_xp := rules.xp_for(level)
	for id in party.active + party.reserve:
		if xp(party, id) < floor_xp:
			party.set_member_value(id, "xp", floor_xp)
