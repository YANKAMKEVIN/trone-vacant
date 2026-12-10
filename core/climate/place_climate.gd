class_name PlaceClimate
extends RefCounted
## Climat d'un lieu jouable : le bloc `climat` de `data/lieux/<id>.json` (région, milieu,
## moment, chapitre), qu'une option de lancement peut remplacer (`--climat=<région>:<moment>`,
## banc d'essai et captures). Rend les conditions de [ClimateResolver], ou un dictionnaire vide
## si le lieu n'a pas de climat (les salles du socle gardent leur éclairage).

const DEFAULT_MOMENT: String = "jour"


## [param block] : le bloc `climat` du lieu ; [param override] : `region` et `moment` imposés
## (une valeur inconnue est ignorée et signalée dans [param problems]).
static func conditions(catalog: ClimateCatalog, block: Dictionary, override: Dictionary = {},
		flags: Dictionary = {}, problems: Array[String] = []) -> Dictionary:
	if block.is_empty():
		return {}
	var region := String(block.get("region", ""))
	var moment := String(block.get("moment", DEFAULT_MOMENT))
	var wanted_region := String(override.get("region", ""))
	if not wanted_region.is_empty():
		if catalog.regions.has(wanted_region):
			region = wanted_region
		else:
			problems.append("région inconnue : %s" % wanted_region)
	var wanted_moment := String(override.get("moment", ""))
	if not wanted_moment.is_empty():
		if wanted_moment in catalog.moments:
			moment = wanted_moment
		else:
			problems.append("moment inconnu : %s" % wanted_moment)
	if not catalog.regions.has(region):
		problems.append("région du lieu inconnue : %s" % region)
		return {}
	return ClimateResolver.resolve(catalog, region, String(block.get("lieu", "")), moment,
		int(block.get("chapitre", 0)), flags)


## Remplacement effectif : celui du lancement, complété par le moment de la partie
## ([param saved_moment], "" = aucun). L'option de lancement l'emporte (banc d'essai, captures).
static func with_saved_moment(override: Dictionary, saved_moment: String) -> Dictionary:
	var out := override.duplicate()
	if not saved_moment.is_empty() and String(out.get("moment", "")).is_empty():
		out["moment"] = saved_moment
	return out


## « lacs_de_brume:matin » → {region, moment} ; « lacs_de_brume » seul garde le moment du lieu.
static func parse_override(value: String) -> Dictionary:
	if value.strip_edges().is_empty():
		return {}
	var parts := value.split(":", true, 1)
	var out := {"region": parts[0].strip_edges()}
	if parts.size() > 1 and not parts[1].strip_edges().is_empty():
		out["moment"] = parts[1].strip_edges()
	return out
