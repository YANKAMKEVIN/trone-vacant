class_name HeroSwitch
extends RefCounted
## Le héros joué : Kamé, ou Sika dans ses chapitres et le bref passage d’Alma aux Veilleuses.
## Logique pure, sans écran ; le nom temporaire du prologue relève de HeroNames.
##
## L'histoire choisit le héros par un drapeau ([constant FLAG] = "sika") ; la partie suit :
## l'équipe du héros qu'on quitte (compagnons, sac, Cauris) est rangée dans
## [member GameState.parties], celle du héros qu'on prend en ressort, ou, la première fois,
## son équipe de départ (`data/partie/heros.json`). Chaque héros garde donc sa route.
## [method sync] est idempotent : il ne fait rien quand l'équipe suit déjà le drapeau.
##
## Équipe commune (dossier 11, après les retrouvailles du gué, drapeau [constant COMMON_FLAG]) :
## l'équipe rangée de Sika rejoint celle de Kamé, qui la mène désormais ([method merge]).

const FLAG: String = "heros"
## Drapeau de l'équipe commune des jumeaux (dossier 11, étape 6).
const COMMON_FLAG: String = "equipe.commune"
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
	if SplitFront.active(state.flags):
		return false
	var id := wanted(state.flags)
	if bool(state.flags.get(COMMON_FLAG, false)):
		id = PartyState.leader()
	var changed := false
	if state.party.chief != id:
		_switch(state, id)
		changed = true
	if bool(state.flags.get(COMMON_FLAG, false)):
		for other: Variant in state.parties.keys():
			merge(state.party, PartyState.from_dict(state.parties[other]))
			state.parties.erase(other)
			changed = true
	return changed


## Fond l'équipe [param other] dans [param party] (dossier 11 : « Kamé obligatoire, Alma libre,
## quatre actifs choisis parmi tous ») : le chef de [param other] prend la deuxième place active
## [D], les autres places actives restent à leurs titulaires, tous les autres vont en réserve ;
## chacun garde ses réglages (expérience, armes, maîtrise) ; les sacs s'additionnent (plafond de
## chaque sorte), les Cauris aussi.
static func merge(party: PartyState, other: PartyState) -> void:
	var newcomers: Array[String] = []
	newcomers.assign(other.active + other.reserve)
	if party.has_member(other.chief):
		newcomers.erase(other.chief)
	else:
		var at := mini(1, party.active.size())
		party.active.insert(at, other.chief)
		if party.active.size() > PartyState.active_max():
			party.reserve.insert(0, party.active.pop_back())
	for id in newcomers:
		if not party.has_member(id):
			party.reserve.append(id)
	for id: String in other.members:
		if not party.members.has(id):
			party.members[id] = (other.members[id] as Dictionary).duplicate(true)
	for item: String in other.bag:
		party.bag[item] = mini(int(party.bag.get(item, 0)) + int(other.bag[item]), PartyState.bag_max())
	party.cauris = mini(party.cauris + other.cauris, PartyState.CAURIS_MAX)


static func _switch(state: GameState, id: String) -> void:
	state.parties[state.party.chief] = state.party.to_dict()
	var stored: Variant = state.parties.get(id)
	if stored is Dictionary:
		var source: Dictionary = (stored as Dictionary).duplicate(true)
		source["chef"] = id
		state.party = PartyState.from_dict(source)
	else:
		state.party = start_party(id)
	state.parties.erase(id)
