class_name ProvinceEvents
extends RefCounted
## Événements de récit de l'Allégeance d'une province ([ProvinceAllegiance]) :
##   {"evenement": "acte", "province": "<id>", "acte": "<id>"}      un acte compte (une fois)
##   {"evenement": "indice", "province": "<id>", "indice": "<id>"}  un indice de la peur cachée
##   {"evenement": "serment", "province": "<id>"}                    le chef jure ou refuse
## La scène continue ensuite et lit les drapeaux posés (serment.<province>=jure, …). Logique
## pure : la scène sauvegarde à sa fin.

const EVENTS: Array[String] = ["acte", "indice", "serment"]


static func handles(event: String) -> bool:
	return event in EVENTS


## Applique [param step] aux drapeaux [param flags] ; faux si rien n'a changé.
static func apply(flags: Dictionary, event: String, step: Dictionary) -> bool:
	var province_id := str(step.get("province", ""))
	if province_id.is_empty() or not FileAccess.file_exists(ProvinceAllegiance.ROOT + province_id + ".json"):
		push_warning("Province inconnue : « %s »" % province_id)
		return false
	var province := ProvinceAllegiance.load_province(province_id)
	match event:
		"acte":
			return province.apply_act(flags, str(step.get("acte", "")))
		"indice":
			return province.note_clue(flags, str(step.get("indice", "")))
		"serment":
			province.swear(flags)
			return true
	return false
