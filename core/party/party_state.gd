class_name PartyState
extends RefCounted
## Équipe, sac et Cauris d'une partie (sauvegarde v2 ; expérience des compagnons en v4 ; rangs
## de forge des armes en v5 ; chef de l'équipe en v6, pour que Sika ait la sienne ; crans de
## maîtrise en v7).
##
## Logique pure, sans écran. Les règles viennent du dossier des systèmes v0 :
##  - quatre actifs au plus, des remplaçants en réserve ;
##  - le chef (le héros joué : Kamé, ou Sika dans ses chapitres) reste toujours dans l'équipe
##    active ; chaque héros a son équipe, son sac et ses Cauris ([HeroSwitch]) ;
##  - dix objets de chaque sorte au plus dans le sac [D : « sorte » = un même objet] ;
##  - une seule monnaie, les Cauris.
## Comme [GameState], une valeur absente ou fausse reprend son défaut : une partie n'est jamais
## refusée pour un champ. Les défauts et les plafonds sont dans `data/partie/depart.json`.

const DATA_PATH: String = "res://data/partie/depart.json"
const CAURIS_MAX: int = 999_999
const MEMBER_TEXT_KEYS: Array[String] = ["arme", "posture", "impregnation"]
const MEMBER_INT_KEYS: Array[String] = ["pv", "xp"]
## Rangs de forge d'un compagnon (v5) : `membres.<id>.rangs` = {arme: rang de 1 à RANK_MAX}.
const RANKS_KEY: String = "rangs"
const RANK_MAX: int = 5
## Crans de maîtrise pris par un compagnon (v7) : `membres.<id>.maitrise` = [id de cran…]
## ([Mastery]).
const MASTERY_KEY: String = "maitrise"

static var _start: Dictionary = {}

## Combattants actifs, dans l'ordre (identifiants de `data/battle/combattants.json`).
var active: Array[String] = []
## Remplaçants, dans l'ordre.
var reserve: Array[String] = []
## Réglages gardés d'un combat à l'autre : id → {pv, xp, arme, posture, impregnation, rangs}.
## `pv` absent = PV pleins (les PV ne remontent pas seuls après un combat). `xp` (v4) :
## expérience totale ([PartyProgress]) ; absente = celle du niveau du profil.
var members: Dictionary = {}
## Sac : identifiant d'objet → quantité (1 à [method bag_max]).
var bag: Dictionary = {}
var cauris: int = 0
## Chef de cette équipe (v6) : le héros qui la mène, toujours actif.
var chief: String = leader()


## Contenu de `data/partie/depart.json` (lu une fois).
static func start_data() -> Dictionary:
	if _start.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		_start = parsed if parsed is Dictionary else {}
	return _start


## Chef d'une partie neuve (Kamé).
static func leader() -> String:
	return str(start_data().get("chef", "kame"))


static func active_max() -> int:
	return maxi(1, int(start_data().get("actifs_max", 4)))


static func bag_max() -> int:
	return maxi(1, int(start_data().get("sac_max", 10)))


## Équipe et sac d'une partie neuve.
static func defaults() -> PartyState:
	return from_dict(start_data())


## Lit [param data] (format de [method to_dict], ou celui de `depart.json`) en corrigeant
## chaque valeur fausse.
static func from_dict(data: Variant) -> PartyState:
	var party := PartyState.new()
	if not data is Dictionary:
		data = start_data()
	var source: Dictionary = data
	var raw_chief: Variant = source.get("chef")
	if raw_chief is String and not (raw_chief as String).is_empty():
		party.chief = raw_chief
	var seen: Dictionary = {}
	for id in _ids(source.get("actifs")):
		if not seen.has(id):
			seen[id] = true
			if party.active.size() < active_max():
				party.active.append(id)
			else:
				party.reserve.append(id)
	for id in _ids(source.get("reserve")):
		if not seen.has(id):
			seen[id] = true
			party.reserve.append(id)
	party._ensure_leader()
	var raw_members: Variant = source.get("membres")
	if raw_members is Dictionary:
		for id: Variant in raw_members:
			if id is String and party.has_member(id) and raw_members[id] is Dictionary:
				party.members[id] = _member(raw_members[id])
	var raw_bag: Variant = source.get("sac")
	if raw_bag is Dictionary:
		for id: Variant in raw_bag:
			var count := _int(raw_bag[id], 0)
			if id is String and not (id as String).is_empty() and count > 0:
				party.bag[id] = mini(count, bag_max())
	party.cauris = clampi(_int(source.get("cauris"), 0), 0, CAURIS_MAX)
	return party


func to_dict() -> Dictionary:
	return {
		"actifs": active.duplicate(),
		"reserve": reserve.duplicate(),
		"membres": members.duplicate(true),
		"sac": bag.duplicate(),
		"cauris": cauris,
		"chef": chief,
	}


# --- Équipe --------------------------------------------------------------------------------

func has_member(id: String) -> bool:
	return active.has(id) or reserve.has(id)


func member_count() -> int:
	return active.size() + reserve.size()


## Ajoute un compagnon : actif s'il reste une place, sinon en réserve. Faux s'il y est déjà.
func add_member(id: String) -> bool:
	if id.is_empty() or has_member(id):
		return false
	if active.size() < active_max():
		active.append(id)
	else:
		reserve.append(id)
	return true


## Échange deux compagnons (actif ↔ actif, actif ↔ réserve, réserve ↔ réserve). Refusé si le
## chef quitterait l'équipe active.
func swap(a: String, b: String) -> bool:
	if a == b or not has_member(a) or not has_member(b):
		return false
	var a_active := active.has(a)
	var b_active := active.has(b)
	if (a == chief and not b_active) or (b == chief and not a_active):
		return false
	var list_a: Array[String] = active if a_active else reserve
	var list_b: Array[String] = active if b_active else reserve
	var index_a := list_a.find(a)
	var index_b := list_b.find(b)
	list_a[index_a] = b
	list_b[index_b] = a
	return true


## Fait passer un remplaçant dans l'équipe active (s'il reste une place).
func promote(id: String) -> bool:
	if not reserve.has(id) or active.size() >= active_max():
		return false
	reserve.erase(id)
	active.append(id)
	return true


## Met un actif en réserve (jamais le chef, jamais le dernier actif).
func demote(id: String) -> bool:
	if not active.has(id) or id == chief or active.size() <= 1:
		return false
	active.erase(id)
	reserve.push_front(id)
	return true


## Réglage gardé d'un compagnon (« arme », « posture », « impregnation », « pv » ou « xp »).
func member_value(id: String, key: String, fallback: Variant = null) -> Variant:
	return (members.get(id, {}) as Dictionary).get(key, fallback)


func set_member_value(id: String, key: String, value: Variant) -> bool:
	if not has_member(id) or not (MEMBER_INT_KEYS.has(key) or MEMBER_TEXT_KEYS.has(key)):
		return false
	var entry: Dictionary = members.get(id, {})
	entry[key] = value
	members[id] = _member(entry)
	return true


## Rangs de forge de [param id] : arme → rang (1 à 5) ; {} sans arme forgée.
func ranks(id: String) -> Dictionary:
	return ((members.get(id, {}) as Dictionary).get(RANKS_KEY, {}) as Dictionary).duplicate()


## Pose le rang de forge de [param weapon] (0 l'efface) ; faux pour un inconnu.
func set_rank(id: String, weapon: String, rank: int) -> bool:
	if not has_member(id) or weapon.is_empty() or rank < 0 or rank > RANK_MAX:
		return false
	var entry: Dictionary = members.get(id, {})
	var r: Dictionary = entry.get(RANKS_KEY, {})
	if rank == 0:
		r.erase(weapon)
	else:
		r[weapon] = rank
	if r.is_empty():
		entry.erase(RANKS_KEY)
	else:
		entry[RANKS_KEY] = r
	members[id] = _member(entry)
	return true


## Crans de maîtrise pris par [param id], dans l'ordre où ils ont été pris.
func mastery(id: String) -> Array[String]:
	return _ids((members.get(id, {}) as Dictionary).get(MASTERY_KEY))


## Remplace les crans de maîtrise de [param id] ([] les efface) ; faux pour un inconnu.
func set_mastery(id: String, crans: Array[String]) -> bool:
	if not has_member(id):
		return false
	var entry: Dictionary = members.get(id, {})
	if crans.is_empty():
		entry.erase(MASTERY_KEY)
	else:
		entry[MASTERY_KEY] = crans.duplicate()
	members[id] = _member(entry)
	return true


## Remet les PV d'un compagnon au plein (repos au foyer).
func heal_full(id: String) -> void:
	if members.has(id):
		(members[id] as Dictionary).erase("pv")


# --- Sac et Cauris -------------------------------------------------------------------------

func count(item: String) -> int:
	return int(bag.get(item, 0))


## Nombre total d'objets dans le sac.
func item_total() -> int:
	var total := 0
	for item: String in bag:
		total += int(bag[item])
	return total


## Ajoute [param amount] objets, plafonnés à [method bag_max] ; rend le nombre vraiment ajouté.
func add_item(item: String, amount: int = 1) -> int:
	if item.is_empty() or amount <= 0:
		return 0
	var added := mini(amount, bag_max() - count(item))
	if added > 0:
		bag[item] = count(item) + added
	return maxi(added, 0)


## Retire [param amount] objets ; faux (et rien ne change) s'il n'y en a pas assez.
func remove_item(item: String, amount: int = 1) -> bool:
	if amount <= 0 or count(item) < amount:
		return false
	if count(item) == amount:
		bag.erase(item)
	else:
		bag[item] = count(item) - amount
	return true


func add_cauris(amount: int) -> void:
	cauris = clampi(cauris + maxi(amount, 0), 0, CAURIS_MAX)


func spend_cauris(amount: int) -> bool:
	if amount < 0 or amount > cauris:
		return false
	cauris -= amount
	return true


# --- Validation ----------------------------------------------------------------------------

func _ensure_leader() -> void:
	if active.has(chief):
		return
	reserve.erase(chief)
	if active.size() >= active_max():
		reserve.push_front(active.pop_back())
	active.push_front(chief)


static func _ids(value: Variant) -> Array[String]:
	var ids: Array[String] = []
	if value is Array:
		for id: Variant in value:
			if id is String and not (id as String).is_empty():
				ids.append(id)
	return ids


static func _member(raw: Dictionary) -> Dictionary:
	var entry := {}
	for key in MEMBER_TEXT_KEYS:
		var text: Variant = raw.get(key)
		if text is String and not (text as String).is_empty():
			entry[key] = text
	for key in MEMBER_INT_KEYS:
		var value := _int(raw.get(key), -1)
		if value >= 0:
			entry[key] = value
	var raw_ranks: Variant = raw.get(RANKS_KEY)
	if raw_ranks is Dictionary:
		var ranks_ := {}
		for weapon: Variant in raw_ranks:
			var rank := _int(raw_ranks[weapon], 0)
			if weapon is String and not (weapon as String).is_empty() and rank > 0:
				ranks_[weapon] = mini(rank, RANK_MAX)
		if not ranks_.is_empty():
			entry[RANKS_KEY] = ranks_
	var crans: Array[String] = []
	for cran in _ids(raw.get(MASTERY_KEY)):
		if not crans.has(cran):
			crans.append(cran)
	if not crans.is_empty():
		entry[MASTERY_KEY] = crans
	return entry


static func _int(value: Variant, fallback: int) -> int:
	if value is int:
		return value
	if value is float and is_finite(value) and value == floorf(value):
		return int(value)
	return fallback
