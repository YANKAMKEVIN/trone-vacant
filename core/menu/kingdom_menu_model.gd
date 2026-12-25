class_name KingdomMenuModel
extends RefCounted
## Ce que montre le menu du royaume (« Sceau solaire », `data/ui/menu_royaume.json`), calculé
## depuis la partie sans aucun nœud : la carte de Kamé, les six entrées (ouvertes ou éteintes
## avec leur raison), l'objectif et l'état de la sauvegarde. L'écran ne fait que l'afficher.

const DATA_PATH: String = "res://data/ui/menu_royaume.json"

## Une entrée : id, nom, icone, etat (ligne sous le nom), ouverte, raison, ecran.
var entries: Array[Dictionary] = []
## Carte de Kamé : nom, maison, niveau, portrait, objet_histoire, chapitre, lieu, temps, cauris.
var hero: Dictionary = {}
var objective: String = ""
var save_text: String = ""
## Vrai si la ligne de sauvegarde doit passer en BRAISE (échec ou écriture bloquée).
var save_failed: bool = false

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return _data


## Compteurs du menu : compagnons de Kamé (sans lui), objets portés (sac et histoire), Cauris,
## entrées vues du bestiaire (« 12 sur 83 »).
static func party_counts(state: GameState) -> Dictionary:
	return {
		"compagnons": maxi(0, state.party.member_count() - 1),
		"objets": BagModel.total(state.party, state.flags),
		"cauris": state.party.cauris,
		"bestiaire": BestiaryModel.count_text("", state.bestiary),
	}


## [param save] : `last_saved_unix`, `now_unix`, `write_status` (Error), `can_write`.
## [param counts] : `compagnons`, `objets`, `cauris` ; vide = ceux de la partie ([method party_counts]).
## [param hidden] : entrées absentes de ce menu (le mode photo n'existe qu'en 3D).
static func build(state: GameState, place_name: String, save: Dictionary,
		counts: Dictionary = {}, hidden: Array = []) -> KingdomMenuModel:
	if counts.is_empty():
		counts = party_counts(state)
	var m := KingdomMenuModel.new()
	var texts: Dictionary = data().get("textes", {})
	for raw: Dictionary in data().get("entrees", []):
		if raw.get("id") in hidden:
			continue
		var entry := raw.duplicate()
		var flag: String = raw.get("ouvre_si", "")
		entry["ouverte"] = flag.is_empty() or bool(state.flags.get(flag, false))
		entry["etat"] = _fill_status(str(raw.get("etat", "")), counts, texts)
		m.entries.append(entry)
	m.hero = (data().get("heros", {}) as Dictionary).duplicate()
	# Sika dans ses chapitres : sa plaque (`data/partie/heros.json`, « menu », renommage compris).
	m.hero.merge(HeroNames.menu(state.party.chief, state.flags), true)
	if state.party.chief == "kame" and CharacterAge.hero_is_adult("kame", state.flags):
		m.hero["portrait"] = "res://data/ui/portraits/kame_adulte.tres"
	if not bool(state.flags.get("objet.demi_cle_aube", false)):
		m.hero["objet_histoire"] = ""
	elif str(state.flags.get("ch11.etape", "")) == "cle":
		m.hero["objet_histoire"] = I18n.t("Clé de l'Aube, dans l'eau du gué")
	elif state.party.chief == "kame" and bool(state.flags.get("alma.nommee", false)):
		m.hero["objet_histoire"] = I18n.t("Clé de l'Aube, portée par Alma")
	m.hero["chapitre"] = str(Chapters.current(state.flags).get("nom", ""))
	m.hero["lieu"] = place_name
	m.hero["temps"] = play_time_text(state.play_time)
	m.hero["cauris"] = int(counts.get("cauris", 0))
	m.hero["niveau"] = TeamModel.level(state.party, state.party.chief)
	var flagged: Variant = state.flags.get(StoryRunner.OBJECTIVE_FLAG)
	m.objective = I18n.shown(flagged) if flagged is String and not (flagged as String).is_empty() \
		else str(data().get("objectif_defaut", ""))
	m._set_save_line(save, texts)
	return m


## Nom affiché de l'entrée [param id] (titre de son écran).
static func entry_name(id: String) -> String:
	for e: Dictionary in data().get("entrees", []):
		if e.get("id") == id:
			return str(e.get("nom", id))
	return id


func entry(id: String) -> Dictionary:
	for e in entries:
		if e.id == id:
			return e
	return {}


## Temps de jeu « 0 h 18 » (heures et minutes, comme la maquette validée).
static func play_time_text(seconds: float) -> String:
	var minutes := int(maxf(0.0, seconds) / 60.0)
	return "%d h %02d" % [minutes / 60, minutes % 60]


static func _fill_status(template: String, counts: Dictionary, texts: Dictionary) -> String:
	if template.contains("{compagnons}"):
		template = template.replace("{compagnons}", _count_text("compagnons", int(counts.get("compagnons", 0)), texts))
	if template.contains("{bestiaire}"):
		template = template.replace("{bestiaire}", str(counts.get("bestiaire", "")))
	if template.contains("{objets}"):
		template = template.replace("{objets}", _count_text("objets", int(counts.get("objets", 0)), texts))
	return template


static func _count_text(kind: String, n: int, texts: Dictionary) -> String:
	var key := "%s_%s" % [kind, "0" if n <= 0 else ("1" if n == 1 else "n")]
	return str(texts.get(key, "")).replace("{n}", str(n))


func _set_save_line(save: Dictionary, texts: Dictionary) -> void:
	if not bool(save.get("can_write", true)):
		save_failed = true
		save_text = texts.get("sauve_bloquee", "")
		return
	if int(save.get("write_status", OK)) != OK:
		save_failed = true
		save_text = texts.get("sauve_echec", "")
		return
	var at := int(save.get("last_saved_unix", 0))
	if at <= 0:
		save_text = texts.get("sauve_jamais", "")
		return
	var minutes := maxi(0, int(save.get("now_unix", at)) - at) / 60
	if minutes < 1:
		save_text = texts.get("sauve_maintenant", "")
	elif minutes < 60:
		save_text = str(texts.get("sauve_minutes", "")).replace("{n}", str(minutes))
	else:
		save_text = str(texts.get("sauve_heures", "")).replace("{n}", str(minutes / 60))
