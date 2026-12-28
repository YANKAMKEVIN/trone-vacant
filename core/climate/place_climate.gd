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
	var result := ClimateResolver.resolve(catalog, region, String(block.get("lieu", "")), moment,
		chapter_of(catalog, region, block, flags), flags)
	if region == String(block.get("region", "")):
		result["lumiere"] = calibrated(result.get("lumiere", {}), block.get("etalonnage", {}), moment)
		# Retouches purement visuelles du récit ; aucun drapeau ni effet météo n’est changé.
		for variant: Dictionary in block.get("etalonnages_conditionnels", []):
			if StoryScene.holds(str(variant.get("si", "")), flags):
				result["lumiere"] = calibrated(result.lumiere, variant.get("etalonnage", {}), moment)
	return result


## Étalonnage du lieu (lot B2) : le bloc `etalonnage` du climat d'un lieu retouche la lumière
## de sa région, pour coller à son image cible (brume, ombre, ciel). Clé `tous` d'abord, puis
## celle du moment ; le `brouillard` se fusionne champ par champ. Sans étalonnage : inchangé.
static func calibrated(light: Dictionary, calibration: Dictionary, moment: String) -> Dictionary:
	if calibration.is_empty():
		return light
	var out := light.duplicate(true)
	for key: String in ["tous", moment]:
		var part: Dictionary = calibration.get(key, {})
		for field: String in part:
			if field == "brouillard":
				var fog: Dictionary = (out.get("brouillard", {}) as Dictionary).duplicate()
				fog.merge(part[field], true)
				out["brouillard"] = fog
			else:
				out[field] = part[field]
	return out


## Chapitre du climat : celui de l'histoire en cours (« numero » de `data/recit/chapitres.json`)
## quand la région a une saison pour lui (les Monts au chapitre 2 : saison sèche), sinon celui
## du lieu. Un même lieu change ainsi de saison d'un chapitre à l'autre.
static func chapter_of(catalog: ClimateCatalog, region: String, block: Dictionary,
		flags: Dictionary) -> int:
	var number := int(Chapters.current(flags).get("numero", -1)) if not flags.is_empty() else -1
	var seasons: Dictionary = (catalog.regions.get(region, {}) as Dictionary).get("chapitres", {})
	if number >= 0 and seasons.has(str(number)):
		return number
	return int(block.get("chapitre", 0))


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
