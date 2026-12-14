class_name ChroniclesModel
extends RefCounted
## Les Chroniques (`data/chroniques/chroniques.json`, bible UI/UX) : le récit de chaque chapitre,
## les secrets du roi trouvés et les visages rencontrés, tirés des drapeaux de la partie.
## Logique pure, sans écran : [ChroniclesScreen] ne fait qu'afficher.

const PATH: String = "res://data/chroniques/chroniques.json"
const SECRETS_PATH: String = "res://data/recit/secrets.json"
const LEXICON_PATH: String = "res://data/chroniques/lexique.json"
const SECRET_PREFIX: String = "secret."
## Lettres accentuées → sans accent, pour ranger le lexique.
const ACCENTS: Dictionary = {"à": "a", "â": "a", "é": "e", "è": "e", "ê": "e", "ë": "e", "î": "i",
	"ï": "i", "ô": "o", "ö": "o", "ù": "u", "û": "u", "ü": "u", "ç": "c", "œ": "oe"}

static var _data: Dictionary = {}
static var _secrets: Dictionary = {}
static var _lexicon: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func lexicon_data() -> Dictionary:
	if _lexicon.is_empty():
		_lexicon = DataFile.load_dict(LEXICON_PATH)
	return _lexicon


static func secrets_data() -> Dictionary:
	if _secrets.is_empty():
		_secrets = DataFile.load_dict(SECRETS_PATH).get("secrets", {})
	return _secrets


static func tabs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Variant in data().get("onglets", []):
		out.append(t)
	return out


## Texte d'interface [param key], {clés} remplacées ; {s} = pluriel de {n}.
static func text(key: String, values: Dictionary = {}) -> String:
	var out := str((data().get("textes", {}) as Dictionary).get(key, key))
	if values.has("n"):
		values = values.duplicate()
		values["s"] = "s" if int(values["n"]) > 1 else ""
	for k: String in values:
		out = out.replace("{%s}" % k, str(values[k]))
	return out


# --- Le récit -------------------------------------------------------------------------------

## Lignes de l'onglet Récit : les chapitres commencés, le plus récent d'abord.
## {id, nom, titre, etat ("en_cours" | "acheve")}.
static func chapter_rows(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in Chapters.started(flags):
		out.push_front({"id": str(c.id), "nom": str(c.get("nom", "")), "titre": str(c.get("titre", "")),
			"etat": "acheve" if Chapters.finished(c, flags) else "en_cours"})
	return out


## Page d'un chapitre : {nom, titre, etat, objectif ("" si achevé), paragraphes}.
static func chapter_page(flags: Dictionary, id: String) -> Dictionary:
	for row in chapter_rows(flags):
		if row.id == id:
			var page := row.duplicate()
			page["paragraphes"] = paragraphs(flags, id)
			var goal: Variant = flags.get(StoryRunner.OBJECTIVE_FLAG, "")
			page["objectif"] = I18n.shown(str(goal)) if row.etat == "en_cours" and goal is String else ""
			return page
	return {}


## Les paragraphes du chapitre [param id] dont la condition tient, dans l'ordre de l'histoire.
static func paragraphs(flags: Dictionary, id: String) -> Array[String]:
	var out: Array[String] = []
	for p: Dictionary in (data().get("recit", {}) as Dictionary).get(id, []):
		if StoryScene.holds(str(p.get("si", "")), flags):
			out.append(str(p.get("texte", "")))
	return out


# --- Les secrets du roi ---------------------------------------------------------------------

## Secrets trouvés (drapeau `secret.<id>`), dans l'ordre du fichier : {id, titre, lieu, texte}.
static func found_secrets(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var all := secrets_data()
	for id: String in all:
		if bool(flags.get(SECRET_PREFIX + id, false)):
			var s: Dictionary = all[id]
			out.append({"id": id, "titre": str(s.get("titre", id)), "texte": str(s.get("texte", "")),
				"lieu": place_name(str(s.get("lieu", "")))})
	return out


## Secrets encore à trouver avant la prochaine technique (tous les « secrets_par_technique »).
static func secrets_before_technique(found: int) -> int:
	var every := maxi(1, int(data().get("secrets_par_technique", 3)))
	return every - found % every


static func place_name(place: String) -> String:
	if place.is_empty():
		return ""
	var path := "res://data/lieux/%s.json" % place
	if not FileAccess.file_exists(path):
		return place
	return str(DataFile.load_dict(path).get("nom", place))


# --- Les visages ----------------------------------------------------------------------------

## Visages rencontrés, dans l'ordre du fichier : {id, nom, paragraphes, portrait}.
static func faces(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for v: Dictionary in data().get("visages", []):
		var lines := _open_lines(v.get("lignes", []), flags)
		if lines.is_empty():
			continue
		var id := str(v.id)
		out.append({"id": id, "nom": StoryCatalog.shared().display_name(id), "paragraphes": lines,
			"portrait": portrait(id)})
	return out


## Portrait peint du personnage [param id] ("" s'il n'en a pas encore).
static func portrait(id: String) -> String:
	var path := "res://assets/ui/portraits/%s.webp" % id
	return path if ResourceLoader.exists(path) else ""


# --- Le lexique d'Ekondo --------------------------------------------------------------------

## Mots du lexique ouverts (première ligne vraie), par ordre alphabétique sans l'article :
## {id, mot, categorie (nom affiché), paragraphes}. Chaque mot grandit avec l'histoire.
static func lexicon(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var names: Dictionary = lexicon_data().get("categories", {})
	for e: Dictionary in lexicon_data().get("entrees", []):
		var lines := _open_lines(e.get("lignes", []), flags)
		if lines.is_empty():
			continue
		var kind := str(e.get("categorie", ""))
		out.append({"id": str(e.id), "mot": str(e.get("mot", e.id)), "categorie": str(names.get(kind, kind)),
			"paragraphes": lines})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return sort_key(a.mot) < sort_key(b.mot))
	return out


## Nombre de mots du lexique, ouverts ou non.
static func lexicon_size() -> int:
	return (lexicon_data().get("entrees", []) as Array).size()


## Texte d'interface du lexique [param key] ({n}, {s}, {total}).
static func lexicon_text(key: String, values: Dictionary = {}) -> String:
	var out := str((lexicon_data().get("textes", {}) as Dictionary).get(key, key))
	if values.has("n"):
		out = out.replace("{s}", "s" if int(values.n) > 1 else "")
	for k: String in values:
		out = out.replace("{%s}" % k, str(values[k]))
	return out


## Clé de tri d'un mot : sans l'article (« L' », « Le », « La », « Les », « The »), sans accent.
static func sort_key(word: String) -> String:
	var w := word.strip_edges()
	for article: String in ["L'", "L’", "Le ", "La ", "Les ", "The "]:
		if w.begins_with(article):
			w = w.substr(article.length())
			break
	var plain := ""
	for ch in w.to_lower():
		plain += ACCENTS.get(ch, ch)
	return plain



## Lignes ouvertes, dans l'ordre : on s'arrête à la première fausse tant qu'aucune n'est vraie.
static func _open_lines(all: Array, flags: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for line: Dictionary in all:
		if StoryScene.holds(str(line.get("si", "")), flags):
			lines.append(str(line.get("texte", "")))
		elif lines.is_empty():
			break
	return lines
