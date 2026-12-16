class_name BattleResolver
extends RefCounted
## Résolution d'une technique ou d'un objet : cibles réelles, coups, dégâts, soins, effets,
## Bouclier, Lié, Riposte, protection de la Garde. Écrit les événements que la présentation
## joue ; ne décide rien (c'est le rôle du joueur ou de [BattleAI]).

## Lien faible vers le combat (pas de cycle de références : le combat se libère seul).
var timing_mult: float = 1.0
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


## Utilise la technique [param id] ; renvoie le poids de l'action (rapide, normal, lourde).
func use(actor: Combatant, id: String, chosen: Array[String], events: Array[Dictionary]) -> String:
	var catalog := _battle.catalog
	var tech := technique_for(actor, id)
	var targets := _battle.targeting.resolve(actor, tech, chosen)
	events.append({"type": "action", "uid": actor.uid, "technique": id,
		"nom": tech.get("nom", id), "categorie": tech.get("categorie", ""),
		"cibles": targets.map(func(c: Combatant) -> String: return c.uid)})
	if _battle.tricks.misses(actor, tech, events):
		return action_weight(actor, tech)
	var landed := false
	var hits := maxi(1, int(tech.get("coups", 1)))
	match String(tech.get("cible", "")):
		"ennemi_hasard":
			for i in hits:
				var pool := _battle.targeting.opponents(actor, true)
				if pool.is_empty():
					break
				landed = _strike(actor, pool[_battle.rng.randi_range(0, pool.size() - 1)], tech,
					events) or landed
		"ennemis_rebond":
			for target in targets:
				landed = _strike(actor, target, tech, events) or landed
		_:
			for target in targets:
				for i in hits:
					if target.is_up():
						landed = _strike(actor, target, tech, events) or landed
				_support(actor, target, tech, events, targets)
	if tech.has("feu_de_camp"):
		# Feu de berger (Tamo, dossier 10) : l'état du terrain épargne son camp quelques tours.
		_battle.terrain.light_fire(actor.side, int(tech["feu_de_camp"]))
		events.append({"type": "feu_de_berger", "uid": actor.uid, "tours": int(tech["feu_de_camp"])})
	_hinder_foes(actor, tech, events)
	if landed and String(tech.get("categorie", "")) == "frapper":
		_battle.gain_energy(actor, int(catalog.rule("energie.frapper_touche", 15)), events)
	_spring_trap(actor, tech, events)
	return action_weight(actor, tech)


## `effets_ennemis` : une technique qui sert l'équipe gêne aussi tous les ennemis debout (la Brume
## du fleuve Voile l'équipe et Ralentit l'adversaire, dossier des systèmes).
## `revele_ennemis` (le Pas d'avance, liée 10) : toutes les faiblesses ennemies sont révélées.
func _hinder_foes(actor: Combatant, tech: Dictionary, events: Array[Dictionary]) -> void:
	var effects: Array = tech.get("effets_ennemis", [])
	var reveal := bool(tech.get("revele_ennemis", false))
	if effects.is_empty() and not reveal:
		return
	for foe in _battle.targeting.opponents(actor, true, true):
		if reveal:
			_battle.tricks.unveil(foe, events)
			_battle.reveal(foe, events)
		for effect: Dictionary in effects:
			_battle.status.apply(actor, foe, String(effect["id"]), float(effect["chance"]), events)


## Piège (Tchami, chapitre 2) : un coup porté au corps à corps par qui se tient sur un piège le
## déclenche (une part de ses PV maximum) ; un coup de loin (`portee` : lance, fronde) l'évite.
func _spring_trap(actor: Combatant, tech: Dictionary, events: Array[Dictionary]) -> void:
	if not actor.is_up() or not actor.has_effect("piege") or bool(tech.get("portee", false)):
		return
	if not tech.has("puissance") or String(tech.get("cible", "")).begins_with("allie") \
			or String(tech.get("cible", "")) == "soi":
		return
	var share := float(_battle.catalog.effect("piege").get("pv_max", 0.12))
	_battle.status.remove(actor, "piege", events)
	hurt(actor, maxi(1, roundi(actor.max_hp * share)), null, events, {"cause": "piege"})


## La technique telle qu'elle s'applique dans la posture actuelle (variantes de posture), avec
## la puissance du rang de forge de son arme ([member Battle.forge]) et de sa maîtrise.
func technique_for(actor: Combatant, id: String) -> Dictionary:
	var tech := _battle.catalog.technique(id).duplicate(true)
	var variant: Dictionary = (tech.get("variantes", {}) as Dictionary).get(actor.posture, {})
	tech.merge(variant, true)
	if tech.has("arme") and tech.has("puissance") and actor.side == Combatant.ALLY:
		var mult := float((_battle.forge.get(actor.base_id, {}) as Dictionary).get(tech.arme, 1.0))
		mult *= 1.0 + float((actor.mastery.get("armes", {}) as Dictionary).get(tech.arme, 0.0))
		if mult != 1.0:
			tech["puissance"] = roundi(float(tech.puissance) * mult)
	if _battle.technique_mults.has(id) and tech.has("puissance"):
		tech["puissance"] = roundi(float(tech.puissance) * float(_battle.technique_mults[id]))
	if _battle.tactics.active() and tech.has("puissance"):
		var tactic_mult := _battle.tactics.power_mult(actor, id)
		if not is_equal_approx(tactic_mult, 1.0):
			tech["puissance"] = roundi(float(tech.puissance) * tactic_mult)
	return tech


func action_weight(actor: Combatant, tech: Dictionary) -> String:
	var imprint: Dictionary = _battle.catalog.imprints.get(actor.imprint, {})
	if String(tech.get("categorie", "")) == "frapper" and bool(imprint.get("frapper_rapide", false)):
		return "rapide"
	return String(tech.get("poids", "normal"))


## Inflige [param amount] à [param target] : Bouclier (brisé net par un coup qui `brise`, la
## masse), chute, Lié, Riposte.
func hurt(target: Combatant, amount: int, source: Combatant, events: Array[Dictionary],
		info: Dictionary = {}) -> void:
	if not target.is_up():
		return
	var absorbed := 0
	if target.has_effect("bouclier") and not bool(info.get("pierce", false)):
		var shield: Dictionary = target.effects["bouclier"]
		absorbed = mini(int(shield.get("amount", 0)), amount)
		shield["amount"] = int(shield.get("amount", 0)) - absorbed
		amount -= absorbed
		if int(shield["amount"]) <= 0 or bool(info.get("brise", false)):
			_battle.status.remove(target, "bouclier", events)
	amount = _battle.momentum.protect(target, amount, source, events)
	target.hp = maxi(target.min_hp, target.hp - amount)
	if source != null:
		target.untouched = false
	var event := {"type": "degats", "uid": target.uid, "montant": amount, "absorbe": absorbed}
	if source != null:
		event["source"] = source.uid
	event.merge(info, false)
	event.erase("pierce")
	event.erase("brise")
	event.erase("furtif")
	events.append(event)
	if target.hp > 0 and target.surrender_at > 0.0 and target.hp <= target.max_hp * target.surrender_at:
		target.surrendered = true
		target.hp = 0
		events.append({"type": "reddition", "uid": target.uid})
	if target.hp == 0:
		_fall(target, events)
	elif target.reinforce_at > 0.0 and not target.called and target.hp <= target.max_hp * target.reinforce_at:
		_battle.call_reinforcement(target, events)
	_share_link(target, amount + absorbed, source, events, info)
	_riposte(target, source, events, info)
	_backlash(target, source, events, info)


## Objet [param id] sur [param target] (soin, réveil, Purifié, Énergie). Un objet qui porte une
## `technique` (la torche de résine, lancée sur un ennemi) la joue sur sa cible.
func use_item(actor: Combatant, id: String, target: Combatant, events: Array[Dictionary]) -> void:
	var item: Dictionary = _battle.catalog.items.get(id, {})
	events.append({"type": "objet", "uid": actor.uid, "objet": id, "nom": item.get("nom", id),
		"cibles": [target.uid] if target != null else []})
	if item.has("technique"):
		var chosen: Array[String] = []
		if target != null:
			chosen.append(target.uid)
		use(actor, String(item.technique), chosen, events)
		return
	var targets: Array[Combatant] = []
	if String(item.get("cible", "")) == "allies":
		targets = _battle.targeting.allies(actor, false)
	elif target != null:
		targets.append(target)
	for t in targets:
		if item.has("reveil") and not t.is_up():
			_revive(t, float(item["reveil"]), events)
		if item.has("soin") and t.is_up():
			_heal(t, int(item["soin"]), events)
		if bool(item.get("purifie", false)):
			_battle.status.purify(t, events)
		if item.has("energie"):
			_battle.gain_energy(t, int(item["energie"]), events)


func _strike(actor: Combatant, target: Combatant, tech: Dictionary,
		events: Array[Dictionary]) -> bool:
	if not tech.has("puissance") or not target.is_up():
		return false
	var catalog := _battle.catalog
	var extra := timing_mult
	var protector := _battle.targeting.protector_for(actor, target, tech)
	if protector != null:
		events.append({"type": "protection", "uid": protector.uid, "protege": target.uid})
		target = protector
		extra *= 1.0 - catalog.rule_f("protection_reduction", 0.3)
	if actor.side == Combatant.ENEMY:
		extra *= _battle.enemy_damage
	extra *= _battle.terrain.damage_mult(actor, tech,
		BattleFormula.element_of(catalog, actor, tech)) * _battle.tricks.highland.damage_mult(actor)
	# Partition ennemie ([BattleDefense]) : le coup se joue en plusieurs temps, chacun défendu à
	# part et portant sa part des dégâts (un seul temps : le coup d'avant).
	var beats := _battle.defense.strike_count(actor)
	var hit := {}
	for k in beats:
		if not target.is_up() or _battle.defense.stops(actor, target, events, k):
			continue
		var one := _hit(actor, target, tech, extra / beats, events)
		hit = one if hit.is_empty() else hit.merged({"amount": int(hit["amount"]) + int(one["amount"])}, true)
	if hit.is_empty():
		return false
	var imprint: Dictionary = catalog.imprints.get(actor.imprint, {})
	if tech.has("vol_de_vie"):
		_drain(actor, int(hit["amount"]) * float(tech["vol_de_vie"]), events)
	if target.is_up():
		for effect: Dictionary in tech.get("effets", []):
			_battle.status.apply(actor, target, String(effect["id"]), float(effect["chance"]), events,
				{"turns": int(effect["tours"])} if effect.has("tours") else {})
		if tech.has("arme") and imprint.has("effet"):
			_battle.status.apply(actor, target, String(imprint["effet"]),
				float(imprint.get("chance", 0.0)) + actor.imprint_mastery("chance"), events)
		if tech.has("recul"):
			_battle.tricks.knock_back(target, float(tech["recul"]), bool(tech.get("renverse", false)),
				events)
	return true


## Un temps de coup : dégâts multipliés par [param extra], portés à [param target].
func _hit(actor: Combatant, target: Combatant, tech: Dictionary, extra: float,
		events: Array[Dictionary]) -> Dictionary:
	var catalog := _battle.catalog
	extra *= _battle.momentum.consume(actor, target, events)
	var before := target.hp
	var hit := BattleFormula.damage(catalog, actor, target, tech, _battle.rng, false, extra)
	if hit["weakness"]:
		_battle.learn_weakness(target, String(hit["element"]), events)
	var imprint: Dictionary = catalog.imprints.get(actor.imprint, {})
	var pierce := bool(tech.get("traverse_bouclier", false)) \
		or (tech.has("arme") and bool(imprint.get("traverse_bouclier", false)))
	hurt(target, int(hit["amount"]), actor, events, {"critique": hit["crit"],
		"faiblesse": hit["weakness"], "resiste": hit["resisted"], "element": hit["element"],
		"pierce": pierce, "brise": bool(tech.get("brise_bouclier", false)), "furtif": _stealthy(tech)})
	_battle.momentum.hit(actor, target, bool(hit["weakness"]), before - target.hp, events)
	return hit


## Ce qu'une technique fait à un allié ou à soi : soin, réveil, effets retirés (`retire`, la
## Trempe d'Abena), Bouclier, effets, Vision.
func _support(actor: Combatant, target: Combatant, tech: Dictionary,
		events: Array[Dictionary], group: Array[Combatant]) -> void:
	var catalog := _battle.catalog
	if tech.has("reveil") and not target.is_up():
		_revive(target, float(tech["reveil"]), events)
	if tech.has("soin") and target.is_up():
		_heal(target, BattleFormula.restore(catalog, actor, target, float(tech["soin"])), events,
			tech)
	for id: String in tech.get("retire", []):
		if target.has_effect(id):
			_battle.status.remove(target, id, events)
	if bool(tech.get("purifie", false)) and target.is_up():
		_battle.status.purify(target, events)
	if bool(tech.get("contre_crue", false)):
		target.flood_guard = true
	if tech.has("bouclier") and target.is_up():
		var amount := roundi(BattleFormula.restore(catalog, actor, target, float(tech["bouclier"]),
			false) * _battle.terrain.shield_mult(target))
		_battle.status.apply(actor, target, "bouclier", 1.0, events, {"amount": amount})
	if tech.has("avance") and target.is_up() and target != actor:
		_battle.queue.pull_forward(target, float(tech["avance"]))
		events.append({"type": "avance", "uid": target.uid})
	if tech.has("energie") and target.is_up():
		_battle.gain_energy(target, int(tech["energie"]), events)
	if bool(tech.get("revele", false)):
		_battle.tricks.unveil(target, events)
		_battle.reveal(target, events)
	if not tech.has("puissance"):
		for effect: Dictionary in tech.get("effets", []):
			var extra := {}
			if String(effect["id"]) == "lie":
				var others := group.filter(func(c: Combatant) -> bool: return c != target)
				if others.is_empty():
					continue
				extra = {"partner": (others[0] as Combatant).uid}
			_battle.status.apply(actor, target, String(effect["id"]), float(effect["chance"]),
				events, extra)


func _heal(target: Combatant, amount: int, events: Array[Dictionary],
		tech: Dictionary = {}) -> void:
	amount = maxi(1, roundi(amount * _battle.terrain.heal_mult(tech, target)))
	var before := target.hp
	target.hp = mini(target.max_hp, target.hp + amount)
	events.append({"type": "soin", "uid": target.uid, "montant": target.hp - before})


## Lien vital (dossier 10) : ce que l'ennemi perd, l'allié le plus blessé de [param actor] le
## gagne [D] (le dossier lie « un allié et un ennemi » ; l'allié est choisi par le jeu).
func _drain(actor: Combatant, amount: float, events: Array[Dictionary]) -> void:
	var hurt_most := BattleAI._most_hurt(_battle.targeting.allies(actor, false))
	if hurt_most == null or amount <= 0.0:
		return
	events.append({"type": "lien_vital", "uid": hurt_most.uid, "source": actor.uid})
	_heal(hurt_most, roundi(amount), events, {"voie": "lien"})


func _revive(target: Combatant, share: float, events: Array[Dictionary]) -> void:
	target.hp = maxi(1, roundi(target.max_hp * share))
	target.ready_at = _battle.queue.now + _battle.queue.delay(target)
	events.append({"type": "releve", "uid": target.uid, "pv": target.hp})


## K.O. écrit d'avance (moment de combat `ko_ennemis`).
func knock_out(target: Combatant, events: Array[Dictionary]) -> void:
	target.hp = 0
	_fall(target, events)


func _fall(target: Combatant, events: Array[Dictionary]) -> void:
	target.defending = false
	target.fell = true
	_battle.status.clear(target, events)
	events.append({"type": "tombe", "uid": target.uid})


## Lié : le partenaire encaisse une part du coup (une seule fois, sans rebond).
func _share_link(target: Combatant, amount: int, source: Combatant,
		events: Array[Dictionary], info: Dictionary) -> void:
	if String(info.get("cause", "")) == "lie" or not target.effects.has("lie"):
		return
	var partner := _battle.find(String((target.effects["lie"] as Dictionary).get("partner", "")))
	if partner != null and partner.is_up():
		var share := maxi(1, roundi(amount * _battle.catalog.rule_f("lie_partage", 0.5)))
		hurt(partner, share, source, events, {"cause": "lie"})


## Un effet qui `brise_attaquant` (la Muraille d'Ekondo, liée 4) pose son effet sur qui frappe
## son porteur, un effet qui `foudroie` le blesse (pas sur les dégâts sans source ni les contrecoups).
func _backlash(target: Combatant, source: Combatant, events: Array[Dictionary],
		info: Dictionary) -> void:
	if source == null or not source.is_up() or info.has("cause") or source.side == target.side:
		return
	for id: String in target.effects.keys():
		var data := _battle.catalog.effect(id)
		var hit := String(data.get("brise_attaquant", ""))
		if not hit.is_empty() and not source.has_effect(hit):
			_battle.status.apply(target, source, hit, 1.0, events)
		# Bouclier d'orage (liée 11) : qui frappe le porteur est foudroyé (part de ses PV max).
		var bolt := float(data.get("foudroie", 0.0))
		if bolt > 0.0 and source.is_up():
			hurt(source, maxi(1, roundi(source.max_hp * bolt)), target, events, {"cause": "orage"})


## Riposte : le prochain coup direct reçu est rendu (une fois).
func _riposte(target: Combatant, source: Combatant, events: Array[Dictionary],
		info: Dictionary) -> void:
	if source == null or not target.is_up() or not source.is_up() or info.has("cause") \
			or not target.has_effect("riposte") or source.side == target.side \
			or bool(info.get("furtif", false)):
		return
	_battle.status.remove(target, "riposte", events)
	var counter := {"puissance": _battle.catalog.effect("riposte").get("puissance", 80),
		"stat": "force", "arme": target.weapon}
	var hit := BattleFormula.damage(_battle.catalog, target, source, counter, _battle.rng)
	events.append({"type": "riposte", "uid": target.uid, "cible": source.uid})
	hurt(source, int(hit["amount"]), target, events, {"cause": "riposte",
		"critique": hit["crit"], "faiblesse": hit["weakness"], "element": hit["element"]})


## Un coup « sans riposte sous » un état (l'Ombre du couvert de Yandé en Pénombre, dossier 08),
## ou toujours `sans_riposte` (la Lame fantôme), ne déclenche pas la Riposte de sa cible.
func _stealthy(tech: Dictionary) -> bool:
	if bool(tech.get("sans_riposte", false)):
		return true
	var state := String(tech.get("sans_riposte_sous", ""))
	return not state.is_empty() and state == _battle.terrain.id
