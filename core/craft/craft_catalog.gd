class_name CraftCatalog
extends RefCounted
## Données de la récolte, du foyer et de la forge (`data/artisanat/artisanat.json`) : recettes,
## rangs de forge, textes. Lues une fois ([method shared]).

const PATH: String = "res://data/artisanat/artisanat.json"

static var _shared: CraftCatalog

## Recettes du foyer : id → {donne: {objet: n}, demande: {objet: n}}, dans l'ordre des données.
var recipes: Dictionary = {}
## Rangs de forge, du premier au dernier : {cauris, demande}.
var ranks: Array[Dictionary] = []
## Puissance gagnée par rang (0,08 = +8 % par rang).
var rank_bonus: float = 0.0
var texts: Dictionary = {}


static func shared() -> CraftCatalog:
	if _shared == null:
		_shared = from_data(DataFile.load_dict(PATH))
	return _shared


static func from_data(data: Dictionary) -> CraftCatalog:
	var c := CraftCatalog.new()
	var raw_recipes: Variant = data.get("recettes", {})
	if raw_recipes is Dictionary:
		for id: Variant in raw_recipes:
			var r: Variant = raw_recipes[id]
			if id is String and r is Dictionary:
				c.recipes[id] = {"donne": _counts(r.get("donne")), "demande": _counts(r.get("demande"))}
	var forge: Dictionary = data.get("forge", {}) if data.get("forge") is Dictionary else {}
	c.rank_bonus = maxf(0.0, float(forge.get("bonus_par_rang", 0.0)))
	for raw: Variant in forge.get("rangs", []):
		if raw is Dictionary:
			c.ranks.append({"cauris": maxi(0, int(raw.get("cauris", 0))),
				"demande": _counts(raw.get("demande"))})
	c.texts = data.get("textes", {}) if data.get("textes") is Dictionary else {}
	return c


## Rang le plus haut qu'une arme peut atteindre.
func max_rank() -> int:
	return ranks.size()


## Coût du rang [param rank] (1 = premier) ; {} au-delà du dernier.
func rank_cost(rank: int) -> Dictionary:
	return ranks[rank - 1] if rank >= 1 and rank <= ranks.size() else {}


## Multiplicateur de puissance d'une arme au rang [param rank].
func power_mult(rank: int) -> float:
	return 1.0 + rank_bonus * clampi(rank, 0, max_rank())


## Texte [param key] avec ses {valeurs} remplacées.
func text(key: String, values: Dictionary = {}) -> String:
	var t := str(texts.get(key, key))
	for k: String in values:
		t = t.replace("{%s}" % k, str(values[k]))
	return t


## Nom d'un moment pour « Attendre » (« jusqu'au soir »).
func moment_text(moment: String) -> String:
	return str((texts.get("moments", {}) as Dictionary).get(moment, moment))


static func _counts(raw: Variant) -> Dictionary:
	var out := {}
	if raw is Dictionary:
		for id: Variant in raw:
			var n := int(raw[id]) if (raw[id] is int or raw[id] is float) else 0
			if id is String and n > 0:
				out[id] = n
	return out
