class_name BattleMenu
extends RefCounted
## Ce que l'écran de commandes propose au combattant du tour (bible UI/UX, « Écran de
## commandes ») : les quatre grandes actions, leurs listes, le mode de choix de la cible et
## l'aperçu. Sans écran, pour que les tests vérifient ce que voit le joueur.

var _battle: Battle


func _init(battle: Battle) -> void:
	_battle = battle


## Les grandes actions : { id, label, hint, enabled }. TECHNIQUES devient VOIES pour qui suit
## une voie ; POSTURE n'existe que pour qui a des postures (Kamé) ; AVANCER, seulement dans un
## combat « Fuir » ([BattleObjective]).
func commands(c: Combatant) -> Array[Dictionary]:
	var catalog := _battle.catalog
	var strike := catalog.technique(c.strike_technique())
	var paths := c.techniques.any(func(t: String) -> bool: return catalog.technique(t).has("voie"))
	var out: Array[Dictionary] = [
		{"id": "frapper", "label": I18n.t("Frapper"), "hint": _weapon_hint(c),
			"enabled": _battle.rules.technique_reason(c, c.strike_technique()).is_empty(),
			"weapon": c.weapon if not c.weapon.is_empty() else String(strike.get("arme", ""))},
		{"id": "techniques", "label": I18n.t("Voies") if paths else I18n.t("Techniques"),
			"hint": _imprint_hint(c, paths), "enabled": not entries(c, "techniques").is_empty()},
	]
	if not c.postures.is_empty() and (not entries(c, "posture").is_empty() \
			or not _battle.is_locked("posture." + c.posture)):
		var name := String((catalog.postures.get(c.posture, {}) as Dictionary).get("nom", ""))
		out.append({"id": "posture", "label": I18n.t("Posture"), "hint": name,
			"enabled": not entries(c, "posture").is_empty()})
	var count := 0
	for id: String in _battle.items:
		count += int(_battle.items[id])
	var bag := entries(c, "objets").filter(func(e: Dictionary) -> bool:
		return e["kind"] != "fuir" or bool(e["enabled"]))
	if not bag.is_empty() or not _battle.is_locked("objets"):
		out.append({"id": "objets", "label": I18n.t("Objets"), "hint": I18n.t("%d dans le sac") % count,
			"enabled": true})
	if strike.is_empty():
		out[0]["enabled"] = false
	if _battle.objective.is_escape() and c.is_ally():
		var reason := _battle.rules.check(BattleAction.make("avancer", c.uid))
		out.append({"id": "avancer", "label": I18n.t("Avancer"), "hint": "%d / %d" % [
			_battle.objective.progress, _battle.objective.cases], "enabled": reason.is_empty(),
			"reason": reason})
	return out


## Lignes du menu [param menu] (techniques, posture, objets) : { kind, id, label, cost,
## detail, enabled, reason }.
func entries(c: Combatant, menu: String) -> Array[Dictionary]:
	var catalog := _battle.catalog
	var out: Array[Dictionary] = []
	match menu:
		"techniques":
			var ids := c.techniques.filter(func(t: String) -> bool:
				return String(catalog.technique(t).get("arme", c.weapon)) == c.weapon)
			for id: String in catalog.techniques:
				if catalog.technique(id).get("categorie", "") == "liee" \
						and c.base_id in catalog.technique(id).get("participants", []) \
						and _has_partner(c, catalog.technique(id)):
					ids.append(id)
			for id: String in ids:
				var tech := catalog.technique(id)
				# Une voie que l'histoire n'a pas ouverte n'existe pas encore (dossier 02).
				if c.is_ally() and _battle.is_locked(BattleRules.voie_key(tech)):
					continue
				var reason := _battle.rules.technique_reason(c, id)
				out.append({"kind": "technique", "id": id, "label": tech.get("nom", id),
					"cost": _battle.rules.cost_of(c, id), "detail": tech.get("description", ""),
					"enabled": reason.is_empty(), "reason": reason,
					"liee": tech.get("categorie", "") == "liee",
					"element": String(tech.get("element", ""))})
		"posture":
			for p in c.postures:
				if p != c.posture and not _battle.is_locked("posture." + p):
					out.append(_row("posture", p, catalog.postures[p].get("nom", p), _change_hint("posture")))
			for w in c.weapons:
				if w != c.weapon and not _battle.is_locked("arme." + w):
					out.append(_row("arme", w, I18n.t("Arme : ") + w.capitalize(), _change_hint("arme")))
			for i in c.imprints:
				if i != c.imprint and not _battle.is_locked("impregnation." + i):
					out.append(_row("impregnation", i, I18n.t("Imprégnation : ") + catalog.imprints[i].get("nom", i),
						I18n.t("Pour tout le combat")))
		"objets":
			for id: String in _battle.items:
				if int(_battle.items[id]) > 0 and not _battle.is_locked("objets"):
					var item: Dictionary = catalog.items.get(id, {})
					var effect := BagModel.effect_text(id, item, catalog)
					var detail := I18n.t("Action rapide")
					if not effect.is_empty(): detail = effect + " · " + detail
					var row := _row("objet", id, "%s ×%d" % [item.get("nom", id), _battle.items[id]], detail)
					if target_choices(c, "objet", id).is_empty():
						row.enabled = false
						row.reason = I18n.t("Aucune cible.") + (" · " + effect if not effect.is_empty() else "")
					out.append(row)
			for r in _battle.side_of(c.side, true):
				if not r.active and r.is_up() and not _battle.is_locked("changer"):
					out.append(_row("changer", r.uid, I18n.t("Changer avec ") + r.display_name, I18n.t("Prend sa place")))
			var flee := _battle.rules.check(BattleAction.make("fuir", c.uid))
			out.append({"kind": "fuir", "id": "", "label": I18n.t("Fuir"), "cost": 0, "detail": "",
				"enabled": flee.is_empty(), "reason": flee})
	return out


## Comment choisir la cible : « ennemi », « deux », « allie », « allie_tombe », « zone »
## (tous à la fois, on valide) ou « aucune ».
func target_mode(c: Combatant, kind: String, id: String) -> String:
	if kind == "objet":
		var target := String((_battle.catalog.items.get(id, {}) as Dictionary).get("cible", "allie"))
		return "zone" if target == "allies" else target
	if kind != "technique":
		return "aucune"
	match String(_battle.resolver.technique_for(c, id).get("cible", "")):
		"ennemi", "ennemi_adjacent", "ennemis_rebond":
			return "ennemi"
		"deux_ennemis":
			return "deux" if _battle.targeting.reachable(c, {"portee": true}).size() > 1 else "ennemi"
		"allie":
			return "allie"
		"allie_tombe":
			return "allie_tombe"
		"ennemis", "allies", "ennemi_hasard":
			return "zone"
	return "aucune"


## Cibles touchables pour ce choix (identifiants).
func target_choices(c: Combatant, kind: String, id: String) -> Array[String]:
	var out: Array[String] = []
	var pool: Array[Combatant] = []
	if kind == "objet" and target_mode(c, kind, id) == "ennemi":
		var item: Dictionary = _battle.catalog.items.get(id, {})
		pool = _battle.targeting.choices(c, _battle.resolver.technique_for(c, String(item.get("technique", ""))))
	elif kind == "objet":
		var mode := target_mode(c, kind, id)
		pool = _battle.targeting.allies(c, mode == "allie_tombe")
		if mode == "allie_tombe":
			pool = BattleTargeting._typed(pool.filter(func(t: Combatant) -> bool: return not t.is_up()))
	else:
		pool = _battle.targeting.choices(c, _battle.resolver.technique_for(c, id))
	for t in pool:
		out.append(t.uid)
	return out


## Aperçu sur la plaque : part de vie enlevée (sans hasard) et effet possible en mots.
func preview(c: Combatant, id: String, target_uid: String) -> Dictionary:
	var target := _battle.find(target_uid)
	var tech := _battle.resolver.technique_for(c, id)
	if target == null or not tech.has("puissance"):
		return {"loss": 0.0, "words": ""}
	var guard := _battle.targeting.protector_for(c, target, tech)
	if guard != null:
		var reduction := 1.0 - _battle.catalog.rule_f("protection_reduction", 0.3)
		var intercepted := BattleFormula.damage(_battle.catalog, c, guard, tech,
			_battle.rng, true, reduction)
		var loss := int(intercepted.amount) * maxi(1, int(tech.get("coups", 1)))
		return {"loss": 0.0, "words": I18n.t("Intercepté par %s") % guard.display_name,
			"receiver": guard.uid, "redirect_loss": float(loss) / guard.max_hp}
	var hit := BattleFormula.damage(_battle.catalog, c, target, tech, _battle.rng, true)
	var total := int(hit["amount"]) * maxi(1, int(tech.get("coups", 1)))
	var words: Array[String] = []
	if hit["weakness"] and String(hit["element"]) in _battle.known_weaknesses(target):
		words.append("faiblesse")
	for e: Dictionary in tech.get("effets", []):
		var name := String(_battle.catalog.effect(e["id"]).get("nom", e["id"])).to_lower()
		words.append(name + (" possible" if float(e["chance"]) < 1.0 else ""))
	return {"loss": float(total) / target.max_hp, "words": " · ".join(words)}


func _row(kind: String, id: String, label: String, detail: String) -> Dictionary:
	return {"kind": kind, "id": id, "label": label, "cost": 0, "detail": detail, "enabled": true,
		"reason": ""}


func _change_hint(kind: String) -> String:
	if not bool(_battle.rules.change_rule(kind).get("prend_le_tour", true)):
		return I18n.t("Sans perdre le tour")
	return I18n.t("Action rapide") if _battle.rules.change_rule(kind).get("poids") == "rapide" \
		else I18n.t("Prend le tour")


func _weapon_hint(c: Combatant) -> String:
	return c.weapon.capitalize() if not c.weapon.is_empty() else ""


func _imprint_hint(c: Combatant, paths: bool) -> String:
	if paths:
		return "%d voies" % c.techniques.size()
	var imprint: Dictionary = _battle.catalog.imprints.get(c.imprint, {})
	return String(imprint.get("nom", I18n.t("Sans imprégnation")))


## Vrai si un autre participant de l'attaque liée [param tech] est dans l'équipe de [param c]
## (actif, remplaçant ou à terre) : sans lui, l'attaque n'apparaît pas du tout.
func _has_partner(c: Combatant, tech: Dictionary) -> bool:
	for other in _battle.side_of(c.side, true):
		if other != c and other.base_id in tech.get("participants", []):
			return true
	return false
