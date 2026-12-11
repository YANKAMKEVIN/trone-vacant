class_name Mastery
extends RefCounted
## Maîtrise (dossier des systèmes v0, section Progression) : des branches par combattant, ouvertes
## par l'histoire, dont les crans se prennent dans l'ordre avec les points de maîtrise (un tous
## les deux niveaux, [Progression]). Logique pure, sans écran.
##
## Les crans pris sont gardés par compagnon dans [PartyState] (sauvegarde v7). Les points
## libres se déduisent : points gagnés au niveau atteint − coût des crans pris. Répartir de
## nouveau (au foyer) est gratuit : les crans s'effacent, les points reviennent.
## Données : `data/progression/maitrise.json`.

const DATA_PATH: String = "res://data/progression/maitrise.json"
const EFFECTS: Array[String] = ["technique", "arme", "stat", "impregnation"]
const STATS: Array[String] = ["pv", "force", "esprit", "defense", "volonte", "vitesse"]

static var _shared: Mastery = null

## id de branche → {combattant, nom, icone, ouverte_si, crans: [{id, nom, cout, effet}]}.
var branches: Dictionary = {}
## id de cran → id de sa branche.
var owner_of: Dictionary = {}
var progress: PartyProgress


static func shared() -> Mastery:
	if _shared == null:
		_shared = from_dict(DataFile.load_dict(DATA_PATH))
	return _shared


static func from_dict(data: Dictionary, progress_: PartyProgress = null) -> Mastery:
	var m := Mastery.new()
	m.progress = progress_ if progress_ != null else PartyProgress.new()
	var raw: Variant = data.get("branches", {})
	if raw is Dictionary:
		for id: Variant in raw:
			if raw[id] is Dictionary and str(id) != "_doc":
				m.branches[str(id)] = raw[id]
				for cran: Dictionary in (raw[id] as Dictionary).get("crans", []):
					m.owner_of[str(cran.get("id", ""))] = str(id)
	return m


## Branches de [param fighter] que l'histoire a ouvertes ([param flags]), dans l'ordre du fichier.
func open_branches(fighter: String, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id: String in branches:
		var b: Dictionary = branches[id]
		if str(b.get("combattant", "")) != fighter:
			continue
		var cond := str(b.get("ouverte_si", ""))
		if cond.is_empty() or StoryScene.holds(cond, flags):
			out.append(id)
	return out


func crans(branch: String) -> Array:
	return (branches.get(branch, {}) as Dictionary).get("crans", [])


func cran(id: String) -> Dictionary:
	for c: Dictionary in crans(str(owner_of.get(id, ""))):
		if str(c.get("id", "")) == id:
			return c
	return {}


func cost(id: String) -> int:
	return maxi(1, int(cran(id).get("cout", 1)))


## Points gagnés par [param fighter] à son niveau actuel.
func earned(party: PartyState, fighter: String) -> int:
	return progress.rules.mastery_points(progress.level(party, fighter))


func spent(party: PartyState, fighter: String) -> int:
	var total := 0
	for id in party.mastery(fighter):
		if owner_of.has(id):
			total += cost(id)
	return total


## Points libres (jamais négatifs).
func free_points(party: PartyState, fighter: String) -> int:
	return maxi(0, earned(party, fighter) - spent(party, fighter))


## Ce qui empêche de prendre le cran [param id] : "" s'il peut l'être, sinon « pris »,
## « inconnu », « fermee » (branche pas encore ouverte), « ordre » (le cran d'avant manque) ou
## « points ».
func refusal(party: PartyState, fighter: String, id: String, flags: Dictionary) -> String:
	var branch := str(owner_of.get(id, ""))
	if branch.is_empty() or str((branches[branch] as Dictionary).get("combattant", "")) != fighter:
		return "inconnu"
	var taken := party.mastery(fighter)
	if taken.has(id):
		return "pris"
	if not open_branches(fighter, flags).has(branch):
		return "fermee"
	for c: Dictionary in crans(branch):
		var cid := str(c.get("id", ""))
		if cid == id:
			break
		if not taken.has(cid):
			return "ordre"
	if free_points(party, fighter) < cost(id):
		return "points"
	return ""


## Prend le cran [param id] ; faux (et rien ne change) s'il est refusé.
func take(party: PartyState, fighter: String, id: String, flags: Dictionary) -> bool:
	if not refusal(party, fighter, id, flags).is_empty():
		return false
	var taken := party.mastery(fighter)
	taken.append(id)
	return party.set_mastery(fighter, taken)


## Répartir de nouveau : efface les crans de toute l'équipe ; rend le nombre de points rendus.
func reset(party: PartyState) -> int:
	var back := 0
	for fighter in party.active + party.reserve:
		back += spent(party, fighter)
		party.set_mastery(fighter, [])
	return back


## Effets des crans pris par [param fighter] : {techniques: [id], armes: {arme: part},
## stats: {stat: part}, impregnations: {imp: {chance, degats}}}.
func effects(party: PartyState, fighter: String) -> Dictionary:
	var out := {"techniques": [], "armes": {}, "stats": {}, "impregnations": {}}
	for id in party.mastery(fighter):
		var e: Dictionary = cran(id).get("effet", {})
		match str(e.get("type", "")):
			"technique":
				(out.techniques as Array).append(str(e.get("technique", "")))
			"arme":
				var a := str(e.get("arme", ""))
				out.armes[a] = float(out.armes.get(a, 0.0)) + float(e.get("puissance", 0.0))
			"stat":
				var s := str(e.get("stat", ""))
				out.stats[s] = float(out.stats.get(s, 0.0)) + float(e.get("part", 0.0))
			"impregnation":
				var i := str(e.get("impregnation", ""))
				var cur: Dictionary = out.impregnations.get(i, {"chance": 0.0, "degats": 0.0})
				cur["chance"] = float(cur.chance) + float(e.get("chance", 0.0))
				cur["degats"] = float(cur.degats) + float(e.get("degats", 0.0))
				out.impregnations[i] = cur
	return out


## Effets de toute l'équipe (id → [method effects]), pour [member Battle.mastery] ; seuls les
## compagnons qui ont pris au moins un cran y figurent.
func team_effects(party: PartyState) -> Dictionary:
	var out := {}
	for fighter in party.active + party.reserve:
		if not party.mastery(fighter).is_empty():
			out[fighter] = effects(party, fighter)
	return out


## Erreurs des données (outil de contrôle et tests) : effets inconnus, techniques absentes du
## [param catalog], crans en double.
func validate(catalog: BattleCatalog) -> Array[String]:
	var errors: Array[String] = []
	var seen := {}
	for branch: String in branches:
		if not catalog.fighters.has(str((branches[branch] as Dictionary).get("combattant", ""))):
			errors.append("%s : combattant inconnu" % branch)
		for c: Dictionary in crans(branch):
			var id := str(c.get("id", ""))
			if seen.has(id):
				errors.append("%s : cran en double" % id)
			seen[id] = true
			var e: Dictionary = c.get("effet", {})
			var kind := str(e.get("type", ""))
			if not kind in EFFECTS:
				errors.append("%s : effet « %s » inconnu" % [id, kind])
			elif kind == "technique" and catalog.technique(str(e.get("technique", ""))).is_empty():
				errors.append("%s : technique « %s » absente" % [id, e.get("technique", "")])
			elif kind == "stat" and not str(e.get("stat", "")) in STATS:
				errors.append("%s : caractéristique « %s » inconnue" % [id, e.get("stat", "")])
			elif kind == "impregnation" and not catalog.imprints.has(str(e.get("impregnation", ""))):
				errors.append("%s : imprégnation « %s » inconnue" % [id, e.get("impregnation", "")])
	return errors
