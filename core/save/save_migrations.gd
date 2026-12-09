class_name SaveMigrations
extends RefCounted
## Migrations du format de sauvegarde, une étape par version.
##
## Règle : chaque fois que [constant CURRENT] augmente, ajouter l'étape `N → N+1` dans
## [method step] **et** une sauvegarde témoin `tests/fixtures/save/vN.json` produite par la build
## d'avant. Les tests relisent chaque témoin avec la build courante : une partie d'un joueur ne
## doit jamais devenir illisible après une mise à jour.
##
## Historique : 1 = socle (jalon A, 2026-12-09).

const CURRENT: int = 1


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
		_:
			push_error("Migration absente : v%d → v%d" % [from_version, from_version + 1])
			return {}


## Étapes connues de [method step] (le jeu réel n'en a pas encore).
func _known_step(_from_version: int) -> bool:
	return false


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
