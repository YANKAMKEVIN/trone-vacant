class_name ProvinceAllegiance
extends RefCounted
## Allégeance chiffrée d'une province (dossier 05, « L'Allégeance chiffrée » ; dossier des
## systèmes) : chaque camp a sa loyauté, la province vaut leur moyenne, et un acte s'ajoute une
## seule fois aux camps, au frère neutre et au compagnon. Tout vit dans les drapeaux de la partie
## (aucune version de sauvegarde) :
##   allegeance.<province>.<camp>   loyauté d'un camp (−100 à +100, 0 au départ)
##   allegeance.<proche>            loyauté d'un proche (départ donné par la province)
##   acte.<province>.<acte>         rang de l'acte (1, 2…) : « Ce qui a compté », dans l'ordre
##   serment.<province>             « jure » ou « refuse » ; serment.<province>.refus : poli, froid
##   indice.<province>.<indice>     indice de la peur cachée vu ; peur.<province>.soupcon au seuil
##   serment.<province>.seconde     serment juré à la seconde chance (chapitre 12)
##   peur.<province>.reglee         peur cachée réglée au chapitre 12 ; unite.<province>.renforcee
## Données : data/provinces/<id>.json, crans : data/allegeance/crans.json.

const ROOT: String = "res://data/provinces/"
const TIERS_PATH: String = "res://data/allegeance/crans.json"
const LIMIT: float = 100.0

var id: String
var data: Dictionary
var tiers: Array


static func load_province(province_id: String) -> ProvinceAllegiance:
	var p := ProvinceAllegiance.new()
	p.id = province_id
	p.data = DataFile.load_dict(ROOT + "%s.json" % province_id)
	p.tiers = DataFile.load_dict(TIERS_PATH).get("crans", [])
	return p


## Identifiants de toutes les provinces décrites, par chapitre.
static func ids() -> Array[String]:
	var found: Array[Dictionary] = []
	for file in DirAccess.get_files_at(ROOT):
		if file.ends_with(".json"):
			var d := DataFile.load_dict(ROOT + file)
			found.append({"id": file.get_basename(), "chapitre": int(d.get("chapitre", 0))})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.chapitre < b.chapitre)
	var out: Array[String] = []
	for f in found:
		out.append(str(f.id))
	return out


func camp_ids() -> Array[String]:
	var out: Array[String] = []
	for c: Dictionary in data.get("camps", []):
		out.append(str(c.id))
	return out


func camp_value(flags: Dictionary, camp: String) -> float:
	return float(flags.get("allegeance.%s.%s" % [id, camp], 0))


## Loyauté de la province : la moyenne de ses camps.
func value(flags: Dictionary) -> float:
	var camps := camp_ids()
	if camps.is_empty():
		return 0.0
	var total := 0.0
	for c in camps:
		total += camp_value(flags, c)
	return total / camps.size()


## Loyauté d'un proche (frère neutre, compagnon), son départ s'il n'a encore rien vécu.
func close_value(flags: Dictionary, who: String) -> float:
	return float(flags.get("allegeance.%s" % who, _close(who).get("depart", 0)))


func sworn(flags: Dictionary) -> bool:
	return str(flags.get("serment.%s" % id, "")) == "jure"


## Cran de la province : {id, nom, monde, technique}.
func tier(flags: Dictionary) -> Dictionary:
	if sworn(flags):
		return _tier_by_id("jure")
	return tier_of(value(flags))


## Cran d'une loyauté [param v] hors serment (un camp, ou la province).
func tier_of(v: float) -> Dictionary:
	var best: Dictionary = tiers[0] if not tiers.is_empty() else {}
	for t: Dictionary in tiers:
		if str(t.id) != "jure" and v >= float(t.min):
			best = t
	return best


## Choix d'un frère neutre au chapitre 13 : « rejoint » (loyauté au seuil ou plus), « ecart »,
## ou « essomba » (sous le seuil d'écart) ; seuils dans data/allegeance/crans.json (« freres »).
func brother_choice(flags: Dictionary, who: String) -> String:
	var limits: Dictionary = DataFile.load_dict(TIERS_PATH).get("freres", {})
	var v := close_value(flags, who)
	if v >= float(limits.get("rejoint", 40)):
		return "rejoint"
	if v >= float(limits.get("ecart", 0)):
		return "ecart"
	return "essomba"


func has_done(flags: Dictionary, act: String) -> bool:
	return flags.has("acte.%s.%s" % [id, act])


## Applique l'acte [param act] (une seule fois) ; faux s'il est inconnu ou déjà fait.
func apply_act(flags: Dictionary, act: String) -> bool:
	var row := _act(act)
	if row.is_empty() or has_done(flags, act):
		return false
	var rank := 1
	for key: String in flags:
		if key.begins_with("acte.%s." % id):
			rank += 1
	flags["acte.%s.%s" % [id, act]] = rank
	var camps: Dictionary = row.get("camps", {})
	for c: String in camps:
		var key := "allegeance.%s.%s" % [id, c]
		flags[key] = _clamp(float(flags.get(key, 0)) + float(camps[c]))
	var close: Dictionary = row.get("proches", {})
	for who: String in close:
		flags["allegeance.%s" % who] = _clamp(close_value(flags, who) + float(close[who]))
	return true


## « Ce qui a compté » : une phrase par acte, dans l'ordre où ils ont eu lieu.
func mattered(flags: Dictionary) -> Array[String]:
	var done: Array[Dictionary] = []
	for row: Dictionary in data.get("actes", []):
		var key := "acte.%s.%s" % [id, row.id]
		if flags.has(key) and not str(row.get("phrase", "")).is_empty():
			done.append({"rang": int(flags[key]), "phrase": str(row.phrase)})
	done.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rang < b.rang)
	var out: Array[String] = []
	for d in done:
		out.append(d.phrase)
	return out


## Le chef jure ou refuse : pose serment.<province> (et la sorte de refus) ; vrai s'il jure.
func swear(flags: Dictionary) -> bool:
	if value(flags) >= float(data.get("seuil_serment", 20)):
		flags["serment.%s" % id] = "jure"
		flags.erase("serment.%s.refus" % id)
		return true
	flags["serment.%s" % id] = "refuse"
	flags["serment.%s.refus" % id] = refusal_kind(flags)
	return false


## Seconde chance (dossier 11, chapitre 12 : une quête par province qui a refusé son serment) :
## l'acte « seconde_chance » compte, puis le chef jure. Pose serment.<province>.seconde. Faux si
## la province n'avait pas refusé.
func second_chance(flags: Dictionary) -> bool:
	if str(flags.get("serment.%s" % id, "")) != "refuse":
		return false
	apply_act(flags, "seconde_chance")
	flags["serment.%s" % id] = "jure"
	flags["serment.%s.seconde" % id] = true
	flags.erase("serment.%s.refus" % id)
	return true


## Peur cachée réglée au chapitre 12 : l'acte « peur_reglee » compte (une fois), et l'unité de la
## province est renforcée pour le siège (peur.<province>.reglee, unite.<province>.renforcee [D]).
func settle_fear(flags: Dictionary) -> bool:
	if flags.has("peur.%s.reglee" % id):
		return false
	apply_act(flags, "peur_reglee")
	flags["peur.%s.reglee" % id] = true
	flags["unite.%s.renforcee" % id] = true
	return true


func refusal_kind(flags: Dictionary) -> String:
	for act: Variant in data.get("refus_froid_si", []):
		if has_done(flags, str(act)):
			return "froid"
	return "froid" if value(flags) < 0.0 else "poli"


func refusal_line(flags: Dictionary) -> String:
	return str(data.get("refus", {}).get(refusal_kind(flags), ""))


## Note un indice de la peur cachée ; au seuil, pose peur.<province>.soupcon. Vrai si nouveau.
func note_clue(flags: Dictionary, clue: String) -> bool:
	var fear: Dictionary = data.get("peur", {})
	if not clue in fear.get("indices", []) or flags.has("indice.%s.%s" % [id, clue]):
		return false
	flags["indice.%s.%s" % [id, clue]] = true
	if clues(flags) >= int(fear.get("seuil", 2)):
		flags["peur.%s.soupcon" % id] = true
	return true


func clues(flags: Dictionary) -> int:
	var n := 0
	for clue: Variant in data.get("peur", {}).get("indices", []):
		if flags.has("indice.%s.%s" % [id, clue]):
			n += 1
	return n


## Multiplicateur de puissance de la technique de province [param technique] (1 sinon).
func technique_factor(flags: Dictionary, technique: String) -> float:
	var t: Dictionary = data.get("technique", {})
	if str(t.get("id", "")) != technique or not bool(tier(flags).get("technique", false)):
		return 1.0
	return 1.0 + float(t.get("bonus", 0.0))


## Multiplicateurs des techniques de toutes les provinces (id → facteur), pour le combat.
static func technique_mults(flags: Dictionary) -> Dictionary:
	var out := {}
	for province_id in ids():
		var p := load_province(province_id)
		var technique := str(p.data.get("technique", {}).get("id", ""))
		var factor := p.technique_factor(flags, technique)
		if not technique.is_empty() and factor != 1.0:
			out[technique] = factor
	return out


func _act(act: String) -> Dictionary:
	for row: Dictionary in data.get("actes", []):
		if str(row.id) == act:
			return row
	return {}


func _close(who: String) -> Dictionary:
	for row: Dictionary in data.get("proches", []):
		if str(row.id) == who:
			return row
	return {}


func _tier_by_id(tier_id: String) -> Dictionary:
	for t: Dictionary in tiers:
		if str(t.id) == tier_id:
			return t
	return {}


static func _clamp(v: float) -> float:
	return clampf(v, -LIMIT, LIMIT)
