class_name BestiaryModel
extends RefCounted
## Le bestiaire tel que le joueur le voit (`data/bestiaire/bestiaire.json`), calculé sans aucun
## nœud depuis ce que la partie sait ([BestiaryLog]) : onglets, lignes de chaque onglet et page
## d'une entrée, avec ce qui se débloque peu à peu. L'écran ([BestiaryScreen]) ne fait que
## l'afficher.
##
## Paliers d'une entrée : `inconnu` (jamais vue : silhouette), `vu` (nom, portrait, régions),
## `connu` (+ la ligne de lore, après [code]seuils.histoire[/code] victoires), `etudie` (+ niveau,
## caractéristiques et techniques, après [code]seuils.caracteristiques[/code] victoires). Les
## faiblesses se montrent dès qu'un combat les a révélées, à tout palier vu. La faune passe de
## `inconnu` à `connu` dès qu'elle est aperçue (elle ne se combat pas).

const DATA_PATH: String = "res://data/bestiaire/bestiaire.json"
const PORTRAITS: String = "res://assets/ui/portraits/%s.webp"
const PALIERS: Array[String] = ["inconnu", "vu", "connu", "etudie"]
## Caractéristiques montrées au palier `etudie`, dans cet ordre.
const STATS: Array[String] = ["pv", "force", "esprit", "defense", "vitesse"]

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return _data


static func text(key: String) -> String:
	return str((data().get("textes", {}) as Dictionary).get(key, key))


## Onglets : `{id, nom}` dans l'ordre des données.
static func tabs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in data().get("categories", []):
		out.append({"id": str(c.get("id", "")), "nom": str(c.get("nom", ""))})
	return out


static func entries() -> Array:
	return data().get("entrees", [])


static func entry(id: String) -> Dictionary:
	for e: Dictionary in entries():
		if e.get("id") == id:
			return e
	return {}


## Profils de combat hors bestiaire (personnages des Chroniques, objets d'exercice, essais).
static func excluded() -> Array:
	return data().get("exclus", [])


## Palier de l'entrée [param e] pour la partie [param log].
static func tier(e: Dictionary, log: BestiaryLog) -> String:
	if e.has("faune"):
		return "connu" if log.fauna.has(str(e.faune)) else "inconnu"
	var seen := 0
	var beaten := 0
	for id: Variant in e.get("profils", []):
		seen += log.seen(str(id))
		beaten += log.beaten(str(id))
	if seen <= 0:
		return "inconnu"
	var steps: Dictionary = data().get("seuils", {})
	if beaten >= int(steps.get("caracteristiques", 3)):
		return "etudie"
	if beaten >= int(steps.get("histoire", 1)):
		return "connu"
	return "vu"


static func beaten(e: Dictionary, log: BestiaryLog) -> int:
	var n := 0
	for id: Variant in e.get("profils", []):
		n += log.beaten(str(id))
	return n


## Profil de combat qui donne nom, portrait, modèle et chiffres : le plus fort déjà vu, sinon
## le premier (une entrée regroupe des profils du même nom à des niveaux différents).
static func shown_profile(e: Dictionary, log: BestiaryLog, catalog: BattleCatalog) -> String:
	var ids: Array = e.get("profils", [])
	if ids.is_empty():
		return ""
	var best := str(ids[0])
	var best_level := -1
	for id: Variant in ids:
		if log.seen(str(id)) <= 0:
			continue
		var level := int((catalog.fighters.get(str(id), {}) as Dictionary).get("niveau", 0))
		if level > best_level:
			best = str(id)
			best_level = level
	return best


## Nom affiché : celui de l'entrée de faune, sinon celui du profil.
static func display_name(e: Dictionary, catalog: BattleCatalog) -> String:
	if e.has("nom"):
		return str(e.nom)
	var ids: Array = e.get("profils", [])
	var profile: Dictionary = catalog.fighters.get(str(ids[0]) if not ids.is_empty() else "", {})
	return str(profile.get("nom", e.get("id", "")))


## Lignes de l'onglet [param category] : `{id, nom, palier, portrait}` (nom vide si inconnu).
static func rows(category: String, log: BestiaryLog, catalog: BattleCatalog) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in entries():
		if e.get("categorie") != category:
			continue
		var t := tier(e, log)
		out.append({"id": str(e.id), "palier": t,
			"nom": display_name(e, catalog) if t != "inconnu" else "",
			"portrait": portrait(e, catalog)})
	return out


## Entrées vues sur le total, pour un onglet ([param category]) ou tout le bestiaire ("").
static func count(category: String, log: BestiaryLog) -> Vector2i:
	var n := Vector2i.ZERO
	for e: Dictionary in entries():
		if category.is_empty() or e.get("categorie") == category:
			n.y += 1
			if tier(e, log) != "inconnu":
				n.x += 1
	return n


static func count_text(category: String, log: BestiaryLog) -> String:
	var n := count(category, log)
	return text("compte").replace("{vus}", str(n.x)).replace("{total}", str(n.y))


## Portrait : celui de l'entrée, sinon du premier profil qui en a un, sinon celui de son modèle.
static func portrait(e: Dictionary, catalog: BattleCatalog) -> String:
	if e.has("portrait"):
		return str(e.portrait)
	for id: Variant in e.get("profils", []):
		var own := str((catalog.fighters.get(str(id), {}) as Dictionary).get("portrait", ""))
		if not own.is_empty():
			return own
	var by_figure := PORTRAITS % figure(e, catalog)
	return by_figure if ResourceLoader.exists(by_figure) else ""


static func figure(e: Dictionary, catalog: BattleCatalog) -> String:
	if e.has("figure"):
		return str(e.figure)
	var ids: Array = e.get("profils", [])
	return str((catalog.fighters.get(str(ids[0]) if not ids.is_empty() else "", {}) as Dictionary).get("figure", ""))


## Page de l'entrée [param id] : tout ce que l'écran peut montrer à ce palier, et rien de plus.
## Clés : id, palier, nom, portrait, figure, regions (noms), lore, vaincus, faune, verrou (texte
## de ce qui manque), faiblesses (`{id, nom}` connues), faiblesses_texte (vide = liste), niveau,
## stats (`{id, nom, valeur}`), techniques (noms, la frappe d'abord), resistances (noms).
static func page(id: String, log: BestiaryLog, catalog: BattleCatalog) -> Dictionary:
	var e := entry(id)
	if e.is_empty():
		return {}
	var t := tier(e, log)
	var p := {"id": id, "palier": t, "faune": e.has("faune"), "portrait": portrait(e, catalog),
		"figure": figure(e, catalog), "nom": "", "regions": [], "lore": "", "verrou": "",
		"faiblesses": [], "faiblesses_texte": "", "niveau": 0, "stats": [], "techniques": [], "resistances": [],
		"vaincus": beaten(e, log)}
	if t == "inconnu":
		p.verrou = text("pas_vu_faune" if e.has("faune") else "pas_vu")
		return p
	p.nom = display_name(e, catalog)
	p.regions = region_names(e)
	var rank := PALIERS.find(t)
	if rank >= PALIERS.find("connu"):
		p.lore = str(e.get("lore", ""))
	if e.has("faune"):
		return p
	_add_weaknesses(p, e, log, catalog)
	var steps: Dictionary = data().get("seuils", {})
	if rank < PALIERS.find("connu"):
		p.verrou = text("verrou_histoire")
		return p
	if rank < PALIERS.find("etudie"):
		var need := int(steps.get("caracteristiques", 3))
		p.verrou = text("verrou_caracteristiques").replace("{n}", str(need)) \
			.replace("{k}", str(p.vaincus))
		return p
	var profile: Dictionary = catalog.fighters.get(shown_profile(e, log, catalog), {})
	p.niveau = int(profile.get("niveau", 0))
	var stats: Dictionary = profile.get("stats", {})
	for s in STATS:
		if stats.has(s):
			p.stats.append({"id": s, "nom": text(s), "valeur": int(stats[s])})
	var moves: Array = [profile.get("frapper", "")]
	moves.append_array(profile.get("techniques", []))
	for tech: Variant in moves:
		var named := str(catalog.technique(str(tech)).get("nom", ""))
		if not named.is_empty() and not p.techniques.has(named):
			p.techniques.append(named)
	for r: Variant in profile.get("resistances", []):
		p.resistances.append(str((catalog.imprints.get(str(r), {}) as Dictionary).get("nom", str(r).capitalize())))
	return p


static func _add_weaknesses(p: Dictionary, e: Dictionary, log: BestiaryLog, catalog: BattleCatalog) -> void:
	var all_known := true
	var has_any := false
	for id: Variant in e.get("profils", []):
		var real: Array = (catalog.fighters.get(str(id), {}) as Dictionary).get("faiblesses", [])
		var known: Array = (log.fights.get(str(id), {}) as Dictionary).get("faiblesses", [])
		has_any = has_any or not real.is_empty()
		for w: Variant in real:
			if known.has(w):
				if not p.faiblesses.any(func(k: Dictionary) -> bool: return k.id == w):
					p.faiblesses.append({"id": str(w), "nom": str((catalog.imprints.get(str(w), {}) as Dictionary)
						.get("nom", str(w).capitalize()))})
			elif log.seen(str(id)) > 0:
				all_known = false
	if p.faiblesses.is_empty():
		p.faiblesses_texte = text("aucune_faiblesse") if not has_any or all_known \
			else text("faiblesse_a_trouver")
	elif not all_known:
		p.faiblesses_texte = text("faiblesse_a_trouver")


## Noms des régions de l'entrée (`data/monde/carte.json`).
static func region_names(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for r: Variant in e.get("regions", []):
		out.append(Journey.region_name(str(r)))
	return out
