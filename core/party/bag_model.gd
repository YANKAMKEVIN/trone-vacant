class_name BagModel
extends RefCounted
## Le sac, sans écran : onglets, contenu d'un onglet, fiche d'un objet, utilisation hors combat
## et objets jetés. Données : `data/partie/objets.json` (sorte, texte, hors combat),
## `data/battle/objets.json` (nom et effets des objets de combat), `data/ui/sac.json` (textes).
##
## Les objets de l'histoire ne sont pas comptés dans le sac : ils viennent des drapeaux du récit
## (`objet.<id>` posé par une scène). Ils ne se perdent donc jamais, ne se jettent pas et ne se
## vendent pas (bible UI/UX).

const ITEMS_PATH: String = "res://data/partie/objets.json"
const UI_PATH: String = "res://data/ui/sac.json"
const STORY_FLAG_PREFIX: String = "objet."
const STORY: String = "histoire"

static var _items: Dictionary = {}
static var _ui: Dictionary = {}


static func ui() -> Dictionary:
	if _ui.is_empty():
		_ui = DataFile.load_dict(UI_PATH)
	return _ui


static func text(key: String, values: Dictionary = {}) -> String:
	var t := str((ui().get("textes", {}) as Dictionary).get(key, key))
	for k: String in values:
		t = t.replace("{%s}" % k, str(values[k]))
	return t


static func tabs() -> Array:
	return ui().get("onglets", [])


## Fiche complète de [param id] : celle du sac fusionnée avec celle du combat (nom, effets).
static func item(id: String) -> Dictionary:
	if _items.is_empty():
		_items = DataFile.load_dict(ITEMS_PATH)
		_items.erase("_doc")
	var entry: Dictionary = (BattleCatalog.shared().items.get(id, {}) as Dictionary).duplicate()
	entry.merge(_items.get(id, {}), true)
	if not entry.has("nom"):
		entry["nom"] = id
	entry["id"] = id
	return entry


## Objets de l'histoire que la partie porte (drapeaux `objet.<id>`).
static func story_items(flags: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for key: Variant in flags:
		if key is String and (key as String).begins_with(STORY_FLAG_PREFIX) and bool(flags[key]):
			ids.append((key as String).trim_prefix(STORY_FLAG_PREFIX))
	ids.sort()
	return ids


## Tous les objets portés : ceux du sac et ceux de l'histoire.
static func total(party: PartyState, flags: Dictionary) -> int:
	return party.item_total() + story_items(flags).size()


## Lignes de l'onglet [param tab] : {id, nom, quantite, sorte}, dans l'ordre des données.
static func rows(party: PartyState, flags: Dictionary, tab: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if tab == STORY:
		for id in story_items(flags):
			result.append({"id": id, "nom": item(id).nom, "quantite": 1, "sorte": STORY})
		return result
	item("")
	var order: Array = _items.keys()
	for id: String in party.bag:
		if not order.has(id):
			order.append(id)
	for id: String in order:
		var entry := item(id)
		if party.count(id) > 0 and str(entry.get("sorte", "tresor")) == tab:
			result.append({"id": id, "nom": entry.nom, "quantite": party.count(id), "sorte": tab})
	return result


## Ligne d'effet de la fiche, vide pour un objet sans effet. Une entrée et un catalogue
## explicites décrivent les valeurs réellement affichées par une bataille.
static func effect_text(id: String, entry: Dictionary = {}, catalog: BattleCatalog = null) -> String:
	var e := item(id) if entry.is_empty() else entry
	if e.has("soin"):
		return text("effet_soin_tous" if str(e.get("cible", "")) == "allies" else "effet_soin", {"n": int(e.soin)})
	if e.has("reveil"):
		return text("effet_reveil", {"pct": roundi(float(e.reveil) * 100.0)})
	if e.has("energie"):
		return text("effet_energie", {"n": int(e.energie)})
	if bool(e.get("purifie", false)):
		return text("effet_purifie")
	if e.has("technique"):
		var source := BattleCatalog.shared() if catalog == null else catalog
		var tech := source.technique(str(e.technique))
		return text("effet_technique", {"nom": str(tech.get("nom", e.technique)),
			"n": int(tech.get("puissance", 0))})
	if str(e.get("sorte", "")) == "materiaux":
		return text("effet_materiau")
	return ""


static func usable_outside(id: String) -> bool:
	var e := item(id)
	return bool(e.get("hors_combat", false)) and e.has("soin")


## Vrai pour un objet qui ne sert qu'en combat (ni soin hors combat, ni matière à travailler).
static func combat_only(id: String) -> bool:
	return not usable_outside(id) and str(item(id).get("sorte", "")) != "materiaux"


static func heals_everyone(id: String) -> bool:
	return str(item(id).get("cible", "")) == "allies"


static func discardable(id: String) -> bool:
	return str(item(id).get("sorte", "")) != STORY


## Utilise [param id] hors combat sur [param target] (ignoré pour un soin de toute l'équipe).
## Rend {ok, soins: {membre: PV rendus}, message}. Rien ne change si personne n'en profite.
static func use(party: PartyState, id: String, target: String) -> Dictionary:
	if not usable_outside(id) or party.count(id) <= 0:
		return {"ok": false, "soins": {}, "message": text("en_combat")}
	var amount := int(item(id).get("soin", 0))
	var targets: Array[String] = []
	if heals_everyone(id):
		targets.append_array(party.active)
		targets.append_array(party.reserve)
	elif party.has_member(target):
		targets.append(target)
	var healed := {}
	for member in targets:
		var missing := TeamModel.max_pv(member, party) - TeamModel.pv(party, member)
		if missing > 0:
			healed[member] = mini(amount, missing)
	if healed.is_empty():
		var message := text("personne") if heals_everyone(id) or target.is_empty() \
			else text("deja_plein", {"nom": TeamModel.name_of(target)})
		return {"ok": false, "soins": {}, "message": message}
	party.remove_item(id)
	for member: String in healed:
		var pv := TeamModel.pv(party, member) + int(healed[member])
		if pv >= TeamModel.max_pv(member, party):
			party.heal_full(member)
		else:
			party.set_member_value(member, "pv", pv)
	var message := text("soigne_tous") if heals_everyone(id) \
		else text("soigne", {"nom": TeamModel.name_of(target), "n": healed[target]})
	return {"ok": true, "soins": healed, "message": message}


## Jette un exemplaire de [param id] (jamais un objet de l'histoire).
static func discard(party: PartyState, id: String) -> bool:
	return discardable(id) and party.remove_item(id)
