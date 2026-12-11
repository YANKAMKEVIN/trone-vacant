class_name BattleRules
extends RefCounted
## Ce qu'un combattant a le droit de faire à son tour, et l'effet de chaque sorte de décision
## (posture, arme, imprégnation, objet, DÉFENDRE, changer, fuir, avancer). Les techniques passent par
## [BattleResolver]. Les raisons de refus sont des phrases courtes montrées au joueur.

## Lien faible vers le combat (pas de cycle de références : le combat se libère seul).
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


## Raison du refus de [param a], ou "" si la décision est permise.
func check(a: BattleAction) -> String:
	var c := _battle.current
	if not _battle.outcome.is_empty():
		return I18n.t("Le combat est fini.")
	if c == null or a.actor != c.uid:
		return I18n.t("Ce n'est pas son tour.")
	if c.is_ally() and _battle.is_locked(lock_key(a)):
		return I18n.t("Pas encore appris.")
	match a.kind:
		"technique":
			var reason := technique_reason(c, a.id)
			return reason if not reason.is_empty() else _target_reason(c,
				_battle.resolver.technique_for(c, a.id), a.targets)
		"posture", "arme", "impregnation":
			return _change_reason(c, a)
		"objet":
			return _item_reason(c, a)
		"defendre":
			return ""
		"changer":
			var other := _battle.find(a.targets[0]) if not a.targets.is_empty() else null
			return "" if other != null and other.side == c.side and not other.active \
				and other.is_up() else I18n.t("Personne pour le remplacer.")
		"fuir":
			return I18n.t("Impossible de fuir ce combat.") if _battle.story else ""
		"avancer":
			return _battle.objective.advance_reason(c)
	return I18n.t("Décision inconnue.")


## Clé de déblocage d'une décision (« defendre », « objets », « posture.assaut »…), "" si
## la décision est toujours permise (FRAPPER, techniques de l'arme portée).
static func lock_key(a: BattleAction) -> String:
	match a.kind:
		"defendre", "changer":
			return a.kind
		"objet":
			return "objets"
		"posture", "arme", "impregnation":
			return "%s.%s" % [a.kind, a.id]
	return ""


## Clé de déblocage d'une technique, "" si elle vient avec son arme : la voie de Sika
## (« voie.soin »…, ouverte par un fragment de mémoire, dossier 02), ou la clé du champ
## `deblocage` d'une technique qu'un secret du roi apprend (« technique.garde_lointaine »).
static func voie_key(tech: Dictionary) -> String:
	if tech.has("deblocage"):
		return String(tech["deblocage"])
	var path := String(tech.get("voie", ""))
	return "" if path.is_empty() or String(tech.get("categorie", "")) != "voie" else "voie." + path


## Raison pour laquelle [param c] ne peut pas lancer [param id] maintenant (sans la cible).
func technique_reason(c: Combatant, id: String) -> String:
	var tech := _battle.catalog.technique(id)
	if tech.is_empty():
		return I18n.t("Technique inconnue.")
	if c.is_ally() and _battle.is_locked(voie_key(tech)):
		return I18n.t("Pas encore appris.")
	if bool(tech.get("une_fois_par_combat", false)) and c.cooldowns.has(id):
		return I18n.t("Une fois par combat.")
	match String(tech.get("categorie", "")):
		"frapper":
			if id != c.strike_technique():
				return I18n.t("Pas avec cette arme.")
		"liee":
			var partner := partner_for(c, tech)
			if partner == null:
				return I18n.t("Les deux doivent être debout.")
			if not _linked_conditions(c, partner, tech):
				return I18n.t("Il manque l'imprégnation ou la voie.")
			if int(c.cooldowns.get(id, 0)) > 0:
				return I18n.t("Encore %d tours.") % int(c.cooldowns[id])
			if partner.energy < cost_of(c, id):
				return I18n.t("%s manque d'Énergie.") % partner.display_name
		_:
			if not id in c.techniques:
				return I18n.t("Technique inconnue.")
			if tech.has("arme") and String(tech["arme"]) != c.weapon:
				return I18n.t("Pas avec cette arme.")
	if c.energy < cost_of(c, id):
		return I18n.t("Énergie insuffisante.")
	if _battle.targeting.choices(c, tech).is_empty() and needs_target(tech):
		return I18n.t("Aucune cible.")
	return ""


## Coût en Énergie, Recueillement compris.
func cost_of(c: Combatant, id: String) -> int:
	var tech := _battle.catalog.technique(id)
	var cost := int(tech.get("cout", 0))
	if String(tech.get("categorie", "")) == "voie" and "recueillement" in c.traits \
			and c == _battle.current and _battle.focused:
		cost -= int(_battle.catalog.rule("recueillement_remise", 10))
	return maxi(0, cost)


## Partenaire d'une attaque liée (l'autre participant, debout sur le terrain), ou null.
func partner_for(c: Combatant, tech: Dictionary) -> Combatant:
	var ids: Array = tech.get("participants", [])
	if not c.base_id in ids:
		return null
	for other in _battle.side_of(c.side):
		if other != c and other.base_id in ids and other.is_fighting():
			return other
	return null


## Joue [param a] (déjà vérifiée) ; renvoie le poids de l'action.
func apply(c: Combatant, a: BattleAction, events: Array[Dictionary]) -> String:
	match a.kind:
		"technique":
			return _use_technique(c, a, events)
		"posture", "arme", "impregnation":
			match a.kind:
				"posture":
					c.posture = a.id
				"arme":
					c.weapon = a.id
				_:
					c.imprint = a.id
			c.changed_this_turn[a.kind] = true
			events.append({"type": a.kind, "uid": c.uid, a.kind: a.id})
			return String(change_rule(a.kind).get("poids", "normal"))
		"objet":
			_battle.items[a.id] = int(_battle.items[a.id]) - 1
			var target := _battle.find(a.targets[0]) if not a.targets.is_empty() else null
			_battle.resolver.use_item(c, a.id, target, events)
			return "rapide"
		"defendre":
			c.defending = true
			events.append({"type": "defendre", "uid": c.uid})
			_battle.gain_energy(c, int(_battle.catalog.rule("energie.defendre", 25)), events)
		"changer":
			_swap(c, _battle.find(a.targets[0]), events)
		"fuir":
			events.append({"type": "fuite", "uid": c.uid})
		"avancer":
			_battle.objective.advance(c, events)
	return "normal"


## Règle d'un changement (posture, arme, imprégnation) : { poids, prend_le_tour }.
func change_rule(kind: String) -> Dictionary:
	return (_battle.catalog.rule("changements", {}) as Dictionary).get(kind,
		{"poids": "normal", "prend_le_tour": true})


## Vrai si la décision [param a] termine le tour (un changement libre ne le termine pas).
func ends_turn(a: BattleAction) -> bool:
	if a.kind in ["posture", "arme", "impregnation"]:
		return bool(change_rule(a.kind).get("prend_le_tour", true))
	return true


## Bonus de Vitesse donné à [param c] par la posture d'un autre combattant de son camp.
func team_speed(c: Combatant) -> float:
	return float(_team_bonus(c).get("vitesse", 0.0))


func team_energy(c: Combatant) -> int:
	return int(_team_bonus(c).get("energie_debut_tour", 0))


## Tous les actifs sont tombés : un remplaçant debout entre, s'il y en a un.
func bring_reserve(events: Array[Dictionary]) -> bool:
	for c in _battle.side_of(Combatant.ALLY, true):
		if not c.active and c.is_up():
			for fallen in _battle.side_of(Combatant.ALLY):
				if not fallen.is_up():
					_swap(fallen, c, events)
					c.ready_at = _battle.queue.now
					return true
	return false


func _use_technique(c: Combatant, a: BattleAction, events: Array[Dictionary]) -> String:
	var tech := _battle.catalog.technique(a.id)
	var cost := cost_of(c, a.id)
	c.energy -= cost
	var partner: Combatant = null
	if String(tech.get("categorie", "")) == "liee":
		partner = partner_for(c, tech)
		partner.energy -= cost
		c.cooldowns[a.id] = int(_battle.catalog.rule("liee_recharge", 3)) + 1
	if bool(tech.get("une_fois_par_combat", false)):
		c.cooldowns[a.id] = 1 << 30
	var weight := _battle.resolver.use(c, a.id, a.targets, events)
	if partner != null and partner.is_up():
		partner.ready_at = _battle.queue.now + _battle.queue.delay(partner, "lourde")
		events.append({"type": "liee", "uid": partner.uid})
	_battle.last_choice[c.uid] = a.to_dict()
	return weight


func _swap(out: Combatant, into: Combatant, events: Array[Dictionary]) -> void:
	var slot := out.slot
	out.active = false
	out.slot = into.slot
	into.active = true
	into.slot = slot
	into.ready_at = _battle.queue.now + _battle.queue.delay(out)
	events.append({"type": "changement", "sort": out.uid, "entre": into.uid})


func _team_bonus(c: Combatant) -> Dictionary:
	for other in _battle.fighters:
		if other != c and other.side == c.side and other.is_fighting() and not other.posture.is_empty():
			var bonus: Dictionary = (_battle.catalog.postures.get(other.posture, {}) as Dictionary
				).get("equipe", {})
			if not bonus.is_empty():
				return bonus
	return {}


func _linked_conditions(c: Combatant, partner: Combatant, tech: Dictionary) -> bool:
	var cond: Dictionary = tech.get("conditions", {})
	var imprint := String(cond.get("impregnation", ""))
	var path := String(cond.get("voie", ""))
	var holder_ok := imprint.is_empty() or c.imprint == imprint or partner.imprint == imprint
	var path_ok := path.is_empty()
	for who in [c, partner]:
		for t: String in (who as Combatant).techniques:
			var known := _battle.catalog.technique(t)
			if String(known.get("voie", "")) == path and not _battle.is_locked(voie_key(known)):
				path_ok = true
	return holder_ok and path_ok


func _change_reason(c: Combatant, a: BattleAction) -> String:
	var owned: Array = c.postures
	var now := c.posture
	if a.kind == "arme":
		owned = c.weapons
		now = c.weapon
	elif a.kind == "impregnation":
		owned = c.imprints
		now = c.imprint
	if not a.id in owned or a.id == now:
		return I18n.t("Indisponible.")
	if c.changed_this_turn.has(a.kind):
		return I18n.t("Une fois par tour.")
	return ""


static func needs_target(tech: Dictionary) -> bool:
	return String(tech.get("cible", "")) in ["ennemi", "ennemi_adjacent", "deux_ennemis",
		"ennemis_rebond", "allie", "allie_tombe"]


func _target_reason(c: Combatant, tech: Dictionary, targets: Array[String]) -> String:
	if not needs_target(tech):
		return ""
	var allowed := _battle.targeting.choices(c, tech)
	if targets.is_empty():
		return I18n.t("Choisis une cible.")
	for uid in targets:
		var t := _battle.find(uid)
		if t == null or not allowed.has(t):
			return I18n.t("Cible hors d'atteinte.")
	return ""


func _item_reason(c: Combatant, a: BattleAction) -> String:
	if int(_battle.items.get(a.id, 0)) <= 0:
		return I18n.t("Plus de cet objet.")
	var item: Dictionary = _battle.catalog.items.get(a.id, {})
	var kind := String(item.get("cible", "allie"))
	if kind == "allies":
		return ""
	var t := _battle.find(a.targets[0]) if not a.targets.is_empty() else null
	if kind == "ennemi":
		if t == null or t.side == c.side or not t.active or not t.is_up():
			return I18n.t("Choisis un ennemi.")
		var tech := _battle.resolver.technique_for(c, String(item.get("technique", "")))
		return "" if _battle.targeting.choices(c, tech).has(t) else I18n.t("Cible hors d'atteinte.")

	if t == null or t.side != c.side or not t.active:
		return I18n.t("Choisis un allié.")
	if kind == "allie_tombe" and t.is_up():
		return I18n.t("Il est encore debout.")
	if kind == "allie" and not t.is_up():
		return I18n.t("Il est tombé : il faut le réveiller.")
	return ""
