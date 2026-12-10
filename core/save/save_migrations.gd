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
## 3 = moment de la journée (climat, lot 5).

const CURRENT: int = 3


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
		_:
			push_error("Migration absente : v%d → v%d" % [from_version, from_version + 1])
			return {}


## Étapes connues de [method step].
func _known_step(from_version: int) -> bool:
	return from_version == 1 or from_version == 2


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
