class_name SaveMigrations
extends RefCounted
## Migrations du format de sauvegarde, une étape par version.
##
## Règle : chaque fois que [constant CURRENT] augmente, ajouter l'étape `N → N+1` dans
## [method step] **et** une sauvegarde témoin `tests/fixtures/save/vN.json` produite par la build
## d'avant. Les tests relisent chaque témoin avec la build courante : une partie d'un joueur ne
## doit jamais devenir illisible après une mise à jour.
##
## Historique : 1 = socle (jalon A, 2026-12-09) ; 2 = équipe, sac et Cauris (menus, lot 2) ;
## 3 = moment de la journée (climat, lot 5) ; 4 = expérience des compagnons (progression) ;
## 5 = récolte prise et rangs de forge (foyer et forge) ; 6 = une équipe par héros (Sika,
## chapitre 3) ; 7 = crans de maîtrise des compagnons (chapitre 2) ; 8 = bestiaire (ennemis
## vus et vaincus, faiblesses, faune aperçue), repris des combats déjà gagnés.

const CURRENT: int = 8


## Version la plus récente que cette build sait écrire.
func current() -> int:
	return CURRENT


## Vrai si l'étape [param from_version] → [param from_version] + 1 existe.
func has_step(from_version: int) -> bool:
	return from_version >= 1 and from_version < current() and _known_step(from_version)


## Contenu migré d'une version à la suivante. Les sous-classes de test redéfinissent cette
## méthode et [method current]. Une étape rend le contenu modifié (jamais l'original).
func step(from_version: int, payload: Dictionary) -> Dictionary:
	match from_version:
		1:
			return _v1_to_v2(payload)
		2:
			return _v2_to_v3(payload)
		3:
			return _v3_to_v4(payload)
		4:
			return _v4_to_v5(payload)
		5:
			return _v5_to_v6(payload)
		6:
			return _v6_to_v7(payload)
		7:
			return _v7_to_v8(payload)
		_:
			push_error("Migration absente : v%d → v%d" % [from_version, from_version + 1])
			return {}


## Étapes connues de [method step].
func _known_step(from_version: int) -> bool:
	return from_version >= 1 and from_version <= 7


## v1 → v2 : la partie reçoit l'équipe, le sac et les Cauris de départ
## (`data/partie/depart.json`) ; le reste ne change pas.
func _v1_to_v2(payload: Dictionary) -> Dictionary:
	var data := payload.duplicate(true)
	if not data.get("party") is Dictionary:
		data["party"] = PartyState.defaults().to_dict()
	return data


## v2 → v3 : le moment de la journée, vide (le lieu garde son moment, comme avant).
func _v2_to_v3(payload: Dictionary) -> Dictionary:
	var data := payload.duplicate(true)
	if not data.get("moment") is String:
		data["moment"] = ""
	return data


## v3 → v4 : chaque compagnon de l'équipe reçoit l'expérience du niveau de son profil
## (`data/battle/combattants.json`), là où il en était ; une expérience déjà là ne change pas.
func _v3_to_v4(payload: Dictionary) -> Dictionary:
	var data := payload.duplicate(true)
	var party: Variant = data.get("party")
	if not party is Dictionary:
		return data
	var members: Variant = party.get("membres")
	if not members is Dictionary:
		members = {}
	var ids: Array = []
	for key in ["actifs", "reserve"]:
		if party.get(key) is Array:
			ids.append_array(party[key])
	var rules := Progression.shared()
	var fighters := BattleCatalog.shared().fighters
	for id: Variant in ids:
		if not id is String:
			continue
		var entry: Dictionary = members.get(id, {}) if members.get(id) is Dictionary else {}
		if not (entry.get("xp") is int or entry.get("xp") is float):
			var level := int((fighters.get(id, {}) as Dictionary).get("niveau", 1))
			entry["xp"] = rules.xp_for(level)
		members[id] = entry
	party["membres"] = members
	return data


## v4 → v5 : rien n'a encore été récolté (`recolte` vide) ; aucune arme n'est forgée (un
## compagnon sans `rangs` a toutes ses armes au rang 0). Une récolte déjà là ne change pas.
func _v4_to_v5(payload: Dictionary) -> Dictionary:
	var data := payload.duplicate(true)
	if not data.get("recolte") is Dictionary:
		data["recolte"] = {}
	return data


## v5 → v6 : l'équipe de la partie est celle de Kamé (`party.chef`) ; aucun autre héros n'a
## encore d'équipe (`equipes` vide). Rien d'autre ne change.
func _v5_to_v6(payload: Dictionary) -> Dictionary:
	var data := payload.duplicate(true)
	if data.get("party") is Dictionary and not (data["party"] as Dictionary).get("chef") is String:
		data["party"]["chef"] = PartyState.leader()
	if not data.get("equipes") is Dictionary:
		data["equipes"] = {}
	return data


## v6 → v7 : aucun cran de maîtrise n'est encore pris (un compagnon sans `maitrise` n'en a
## aucun ; ses points gagnés l'attendent). Rien d'autre ne change.
func _v6_to_v7(payload: Dictionary) -> Dictionary:
	return payload.duplicate(true)


## v7 → v8 : le bestiaire part des combats déjà gagnés ou perdus de la partie (drapeaux
## `issue.<groupe>` des lieux, [BestiaryBackfill]) ; un bestiaire déjà là ne change pas.
func _v7_to_v8(payload: Dictionary) -> Dictionary:
	var data := payload.duplicate(true)
	if not data.get("bestiaire") is Dictionary:
		var flags: Dictionary = data.get("flags") if data.get("flags") is Dictionary else {}
		data["bestiaire"] = BestiaryBackfill.from_flags(flags).to_dict()
	return data


## Applique toutes les étapes de [param from_version] à [method current]. Rend {} si une
## étape manque ou échoue (la sauvegarde est alors refusée, jamais écrasée).
func upgrade(payload: Dictionary, from_version: int) -> Dictionary:
	var data := payload.duplicate(true)
	for version in range(from_version, current()):
		if not has_step(version):
			return {}
		data = step(version, data)
		if data.is_empty():
			return {}
	return data
