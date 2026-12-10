class_name Finds
extends RefCounted
## Trouvailles d'un lieu (section `trouvailles` de `data/lieux/<id>.json`) : ce qui récompense le
## détour au bout d'un cul-de-sac, d'un belvédère ou d'un raccourci. Une trouvaille se prend une
## fois ; le drapeau `trouvaille.<lieu>.<id>` le garde dans la sauvegarde (aucun champ nouveau).
##
## Champs : `id`, `position` [x, z], `modele` et `hauteur` (ce qu'on voit : jarre, coffre),
## `verbe` (PRENDRE par défaut, OUVRIR pour un coffre), `objet` et `quantite` (1 par défaut) ou
## `cauris`, `si` (condition du récit), `rayon` (portée du bouton, 1 m).

const TEXTS_PATH: String = "res://data/ui/trouvailles.json"
const FLAG_PREFIX: String = "trouvaille."
const DEFAULT_VERB: String = "PRENDRE"

static var _texts: Dictionary = {}


static func flag(place_id: String, find_id: String) -> String:
	return FLAG_PREFIX + place_id + "." + find_id


## Trouvailles de [param place_data] encore à prendre avec [param flags].
static func available(place_id: String, place_data: Dictionary, flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for find: Dictionary in place_data.get("trouvailles", []):
		if flags.get(flag(place_id, str(find.get("id", ""))), false):
			continue
		if not StoryScene.holds(str(find.get("si", "")), flags):
			continue
		out.append(find)
	return out


## Kamé prend [param find] : objet au sac (dans la limite du sac) ou cauris, drapeau posé. Rend le
## texte de la bannière ; si le sac est plein, rien n'est pris et la trouvaille reste.
static func take(place_id: String, find: Dictionary, state: GameState) -> String:
	if find.has("cauris"):
		var amount := int(find.cauris)
		state.party.add_cauris(amount)
		state.flags[flag(place_id, str(find.id))] = true
		return text("cauris", {"n": amount})
	var item := str(find.get("objet", ""))
	var wanted := int(find.get("quantite", 1))
	var name := str(BagModel.item(item).get("nom", item))
	var added := state.party.add_item(item, wanted)
	if added <= 0:
		return text("plein", {"nom": name})
	state.flags[flag(place_id, str(find.id))] = true
	return text("objet" if added > 1 else "objet_seul", {"nom": name, "n": added})


static func text(key: String, values: Dictionary = {}) -> String:
	if _texts.is_empty():
		_texts = DataFile.load_dict(TEXTS_PATH).get("textes", {})
	var t := str(_texts.get(key, key))
	for k: String in values:
		t = t.replace("{%s}" % k, str(values[k]))
	return t


## Problèmes des données (vide si tout va bien) : identifiants uniques, objet connu ou cauris.
static func validate(place_data: Dictionary) -> Array[String]:
	var problems: Array[String] = []
	var seen := {}
	for find: Dictionary in place_data.get("trouvailles", []):
		var id := str(find.get("id", ""))
		if id.is_empty() or seen.has(id):
			problems.append("trouvaille sans identifiant unique : « %s »" % id)
		seen[id] = true
		if find.has("cauris"):
			if int(find.cauris) <= 0:
				problems.append("trouvaille %s : cauris à donner" % id)
		elif not BagModel.item(str(find.get("objet", ""))).has("sorte"):
			problems.append("trouvaille %s : objet inconnu « %s »" % [id, find.get("objet", "")])
		if (find.get("position", []) as Array).size() != 2:
			problems.append("trouvaille %s : position [x, z] attendue" % id)
	return problems
