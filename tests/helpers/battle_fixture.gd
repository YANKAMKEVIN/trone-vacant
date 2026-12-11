class_name BattleFixture
extends RefCounted
## Combats d'essai pour les tests : les vraies règles, techniques et effets du jeu, mais des
## combattants aux chiffres ronds, pour que chaque règle se vérifie à la main.

## Profil aux chiffres ronds ; [param extra] remplace des champs (stats fusionnées).
static func profile(extra: Dictionary = {}) -> Dictionary:
	var p := {"nom": "Essai", "stats": {"pv": 200, "force": 30, "esprit": 30, "defense": 20,
		"volonte": 20, "vitesse": 20}, "frapper": "frapper_garde", "techniques": []}
	for key: String in extra:
		if key == "stats":
			(p["stats"] as Dictionary).merge(extra["stats"], true)
		else:
			p[key] = extra[key]
	return p


## Catalogue du jeu où la rencontre « test » oppose [param allies] à [param enemies]
## (id → profil, dans l'ordre). [param team] et [param foes] : entrées de rencontre.
static func catalog(fighters: Dictionary, team: Array, foes: Array, story: bool = false,
		items: Dictionary = {}) -> BattleCatalog:
	var sources := {}
	for name in BattleCatalog.FILES:
		sources[name] = DataFile.load_dict(BattleCatalog.DIR + name + ".json")
	sources["combattants"] = fighters
	# Dégâts ennemis à ×1 : les tests de règles se vérifient à la main (le durcissement a le sien).
	sources["rencontres"] = {"test": {"histoire": story, "equipe": team, "ennemis": foes,
		"degats_ennemis": 1.0,
		"objets": items}}
	return BattleCatalog.from_dicts(sources)


## Un contre un : « heros » (allié) contre « ennemi ».
static func duel(hero: Dictionary = {}, foe: Dictionary = {}, seed_: int = 1) -> Battle:
	var c := catalog({"heros": profile(hero), "ennemi": profile(foe)},
		[{"id": "heros"}], [{"id": "ennemi"}])
	var b := Battle.create(c, "test", seed_)
	b.start()
	return b


## Donne la main à [param uid] (les tests de règles choisissent qui agit).
static func give_turn(b: Battle, uid: String) -> Combatant:
	b.current = b.find(uid)
	return b.current


static func act(b: Battle, kind: String, actor: String, id: String = "",
		targets: Array[String] = []) -> Array[Dictionary]:
	give_turn(b, actor)
	return b.perform(BattleAction.make(kind, actor, id, targets))


static func of_type(events: Array[Dictionary], type: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in events:
		if e["type"] == type:
			out.append(e)
	return out
