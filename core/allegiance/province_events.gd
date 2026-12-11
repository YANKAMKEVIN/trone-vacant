class_name ProvinceEvents
extends RefCounted
## Événements de récit de l'Allégeance d'une province ([ProvinceAllegiance]) :
##   {"evenement": "acte", "province": "<id>", "acte": "<id>"}      un acte compte (une fois)
##   {"evenement": "indice", "province": "<id>", "indice": "<id>"}  un indice de la peur cachée
##   {"evenement": "serment", "province": "<id>"}                    le chef jure ou refuse
##   {"evenement": "seconde_chance", "province": "<id>"}             un refus devient serment (ch. 12)
##   {"evenement": "peur_reglee", "province": "<id>"}                la peur cachée est réglée (ch. 12)
##   {"evenement": "choix_frere", "province": "<id>", "proche": "<id>", "drapeau": "<clé>"}
##       le frère neutre choisit : <clé> = rejoint | ecart | essomba (chapitre 13)
## La scène continue ensuite et lit les drapeaux posés (serment.<province>=jure, …). Logique
## pure : la scène sauvegarde à sa fin.

const EVENTS: Array[String] = ["acte", "indice", "serment", "seconde_chance", "peur_reglee",
	"choix_frere"]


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
		"seconde_chance":
			return province.second_chance(flags)
		"peur_reglee":
			return province.settle_fear(flags)
		"choix_frere":
			var key := str(step.get("drapeau", ""))
			if key.is_empty():
				return false
			flags[key] = province.brother_choice(flags, str(step.get("proche", "")))
			return true
	return false
