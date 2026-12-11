class_name BattleFormula
extends RefCounted
## Formules du combat (dossier des systèmes v0, « Les dégâts ») :
## dégâts = puissance × attaque ÷ (attaque + défense de la cible) × multiplicateurs,
## les multiplicateurs (élément, posture, effets, critique) se multipliant, plafonnés.
## L'attaque est la Force (coups physiques, contre la Défense) ou l'Esprit (contre la Volonté).
## Tout le hasard passe par le [RandomNumberGenerator] du combat : même graine, même combat.


## Résultat d'un coup : { amount, crit, weakness, resisted, element }.
## [param expected] : sans hasard ni critique (aperçu de la cible avant de valider).
static func damage(catalog: BattleCatalog, attacker: Combatant, target: Combatant,
		tech: Dictionary, rng: RandomNumberGenerator, expected: bool = false,
		extra_mult: float = 1.0) -> Dictionary:
	var stat := String(tech.get("stat", "force"))
	var attack := attacker.stat(stat)
	var guard := target.stat("volonte") if stat == "esprit" else target.defense(catalog)
	guard *= 1.0 - float(tech.get("ignore_defense", 0.0))
	var base := float(tech.get("puissance", 0)) * attack / maxf(1.0, attack + guard)
	var element := element_of(catalog, attacker, tech)
	var mult := extra_mult * (1.0 + attacker.damage_bonus(catalog))
	var weak := is_weak(catalog, attacker, target, element)
	var resisted := not weak and element in target.resistances
	if weak:
		mult *= catalog.rule_f("faiblesse", 1.5)
	elif resisted:
		mult *= catalog.rule_f("resistance", 0.5)
	if attacker.has_effect("voile"):
		mult *= 1.0 + float(catalog.effect("voile").get("attaque_bonus", 0.5))
	if target.defending:
		mult *= 1.0 - catalog.rule_f("defendre_reduction", 0.5)
	for id: String in target.effects:
		mult *= 1.0 + float(catalog.effect(id).get("degats_recus", 0.0))
	var crit := false
	# L'Œil de l'orage (liée 6) : la faiblesse vue par Alma prend le critique à coup sûr.
	var sure := weak and bool(tech.get("critique_sur_faiblesse", false))
	if not expected and (sure or rng.randf() < catalog.rule_f("critique.chance", 0.05)):
		crit = true
		mult *= catalog.rule_f("critique.mult", 1.5)
	mult = minf(mult, catalog.rule_f("mult_max", 3.0))
	var spread := catalog.rule_f("variation", 0.05)
	var roll := 1.0 if expected else 1.0 + rng.randf_range(-spread, spread)
	var amount := maxi(1, roundi(base * mult * roll))
	return {"amount": amount, "crit": crit, "weakness": weak, "resisted": resisted,
		"element": element}


## Élément d'un coup : celui de la technique, sinon celui de l'arme imprégnée (coups d'arme).
static func element_of(catalog: BattleCatalog, attacker: Combatant, tech: Dictionary) -> String:
	var element := String(tech.get("element", ""))
	if element.is_empty() and tech.has("arme"):
		element = attacker.weapon_element(catalog)
	return element


## Faiblesse touchée : l'élément est une faiblesse de la cible, ou le Souffle du roi frappe un
## ennemi ordinaire.
static func is_weak(catalog: BattleCatalog, attacker: Combatant, target: Combatant,
		element: String) -> bool:
	if element.is_empty():
		return false
	if element in target.weaknesses:
		return true
	var imprint: Dictionary = catalog.imprints.get(attacker.imprint, {})
	return target.ordinary and element == String(imprint.get("element", "")) \
		and bool(imprint.get("faiblesse_universelle", false))


## Soin ou Bouclier de puissance [param power] : puissance × Esprit ÷ (Esprit + référence).
## Les soins reçus par un porteur de l'imprégnation Eau sont renforcés.
static func restore(catalog: BattleCatalog, caster: Combatant, target: Combatant,
		power: float, is_heal: bool = true) -> int:
	var spirit := caster.stat("esprit")
	var amount := power * spirit / maxf(1.0, spirit + catalog.rule_f("soin_reference", 30.0))
	if is_heal:
		var imprint: Dictionary = catalog.imprints.get(target.imprint, {})
		amount *= 1.0 + float(imprint.get("soins_recus", 0.0))
	return maxi(1, roundi(amount))


## Durée d'un effet posé par [param source] sur [param target] : la Volonté de la cible ôte un
## tour quand elle dépasse nettement l'Esprit de l'attaquant ; trois tours au plus.
static func effect_turns(catalog: BattleCatalog, source: Combatant, target: Combatant,
		effect_id: String) -> int:
	var turns := int(catalog.effect(effect_id).get("duree", 0))
	if turns <= 0:
		return 0
	var negative := bool(catalog.effect(effect_id).get("negatif", false))
	if negative and source != null and source.side != target.side \
			and target.stat("volonte") > source.stat("esprit") * catalog.rule_f("volonte_marge", 1.25):
		turns -= 1
	return clampi(turns, 1, int(catalog.rule("effet_duree_max", 3)))
