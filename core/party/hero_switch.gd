class_name HeroSwitch
extends RefCounted
## Le héros joué : Kamé, ou Sika dans ses chapitres (dossier 02). Logique pure, sans écran.
##
## L'histoire choisit le héros par un drapeau ([constant FLAG] = "sika") ; la partie suit :
## l'équipe du héros qu'on quitte (compagnons, sac, Cauris) est rangée dans
## [member GameState.parties], celle du héros qu'on prend en ressort, ou, la première fois,
## son équipe de départ (`data/partie/heros.json`). Chaque héros garde donc sa route.
## [method sync] est idempotent : il ne fait rien quand l'équipe suit déjà le drapeau.

const FLAG: String = "heros"
const DATA_PATH: String = "res://data/partie/heros.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return _data


## Héros voulu par les drapeaux (Kamé sans drapeau, ou si le héros est inconnu).
static func wanted(flags: Dictionary) -> String:
	var raw: Variant = flags.get(FLAG)
	if raw is String and heroes().has(raw):
		return raw
	return PartyState.leader()


## Identifiants des héros jouables.
static func heroes() -> Dictionary:
	return data().get("heros", {})


## Réglages d'un héros (`locomotion`, `equipe`, `menu`) ; {} s'il est inconnu.
static func hero(id: String) -> Dictionary:
	return heroes().get(id, {})


## Équipe de départ de [param id] (celle de `depart.json` pour Kamé).
static func start_party(id: String) -> PartyState:
	var raw: Variant = hero(id).get("equipe")
	if not raw is Dictionary:
		return PartyState.defaults()
	var source: Dictionary = (raw as Dictionary).duplicate(true)
	source["chef"] = id
	return PartyState.from_dict(source)


## Fait suivre à [param state] le héros de ses drapeaux ; vrai si l'équipe a changé.
static func sync(state: GameState) -> bool:
	var id := wanted(state.flags)
	if state.party.chief == id:
		return false
	state.parties[state.party.chief] = state.party.to_dict()
	var stored: Variant = state.parties.get(id)
	if stored is Dictionary:
		var source: Dictionary = (stored as Dictionary).duplicate(true)
		source["chef"] = id
		state.party = PartyState.from_dict(source)
	else:
		state.party = start_party(id)
	state.parties.erase(id)
	return true
