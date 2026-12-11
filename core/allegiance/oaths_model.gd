class_name OathsModel
extends RefCounted
## Ce que montre l'écran des Serments (dossier 05, bible UI) : les provinces que Kamé connaît
## (drapeau province.<id>, ou un acte qui y a compté), leur cran, ceux de leurs camps, le serment
## et « Ce qui a compté ». Jamais un chiffre : le joueur voit pourquoi, jamais combien.

const TEXTS_PATH: String = "res://data/allegeance/crans.json"


static func text(key: String, values: Dictionary = {}) -> String:
	return str(DataFile.load_dict(TEXTS_PATH).get("textes", {}).get(key, key)).format(values)


static func known(flags: Dictionary, province_id: String) -> bool:
	if bool(flags.get("province.%s" % province_id, false)):
		return true
	for key: String in flags:
		if key.begins_with("acte.%s." % province_id):
			return true
	return false


## Lignes de la liste : {id, nom, droite (le cran)}.
static func rows(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in ProvinceAllegiance.ids():
		if not known(flags, id):
			continue
		var p := ProvinceAllegiance.load_province(id)
		out.append({"id": id, "nom": str(p.data.get("nom", id)), "droite": str(p.tier(flags).get("nom", ""))})
	return out


## Page d'une province : {nom, chef, cran, crans [{id, nom, actif}], camps [{nom, cran}],
## serment, compte}.
static func page(flags: Dictionary, province_id: String) -> Dictionary:
	if not known(flags, province_id):
		return {}
	var p := ProvinceAllegiance.load_province(province_id)
	var current := p.tier(flags)
	var tiers: Array[Dictionary] = []
	for t: Dictionary in p.tiers:
		tiers.append({"id": str(t.id), "nom": str(t.nom), "actif": t.id == current.id})
	var camps: Array[Dictionary] = []
	for c: Dictionary in p.data.get("camps", []):
		camps.append({"nom": str(c.nom), "cran": str(p.tier_of(p.camp_value(flags, str(c.id))).nom)})
	var chef := str(p.data.get("chef", ""))
	var oath := text("attente", {"chef": chef})
	match str(flags.get("serment.%s" % province_id, "")):
		"jure":
			oath = text("jure", {"chef": chef})
		"refuse":
			oath = text("refuse", {"chef": chef, "refus": p.refusal_line(flags)})
	return {"nom": str(p.data.get("nom", province_id)), "chef": chef, "cran": current, "crans": tiers,
		"camps": camps, "serment": oath, "compte": p.mattered(flags)}
