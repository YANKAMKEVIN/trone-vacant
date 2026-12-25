class_name HeroNames
extends RefCounted
## Le nom d'un héros à l'écran, qui peut changer avec l'histoire (dossier 11 : Sika devient Alma
## sur toutes les fiches quand les deux moitiés de la clé s'emboîtent au gué. Entre le prologue
## et ce gué, son nom d'Alma reste secret. Aux Veilleuses, le bref passage jouable du prologue
## conserve au contraire son nom connu d'Alma). Logique pure, sans écran.
##
## Données : `data/partie/heros.json`, `heros.<id>.renommage` = {drapeau, nom, menu} : une fois
## le drapeau posé, [method name_of] rend `nom` (combat, équipe, répliques) et [method menu] fond
## `menu` dans sa plaque du menu du royaume.
## [member flags] est le dictionnaire de drapeaux de la partie en cours (posé par l'autoload Saves
## à chaque partie chargée ou neuve) : le même objet, donc toujours à jour.

static var flags: Dictionary = {}


## Le renommage de [param id] s'il est en vigueur avec [param with_flags], sinon {}.
static func renaming(id: String, with_flags: Dictionary = flags) -> Dictionary:
	var hero := HeroSwitch.hero(id)
	var first: Dictionary = hero.get("renommage_prologue", {})
	if not first.is_empty() and bool(with_flags.get(str(first.get("drapeau", "")), false)):
		return first
	var raw: Variant = hero.get("renommage")
	if not raw is Dictionary:
		return {}
	var flag := String((raw as Dictionary).get("drapeau", ""))
	return raw if not flag.is_empty() and bool(with_flags.get(flag, false)) else {}


## Nom affiché de [param id] : son nouveau nom s'il a changé, sinon [param fallback].
static func name_of(id: String, fallback: String, with_flags: Dictionary = flags) -> String:
	return String(renaming(id, with_flags).get("nom", fallback))


## Plaque du menu de [param id] (`menu` de heros.json), renommage compris.
static func menu(id: String, with_flags: Dictionary = flags) -> Dictionary:
	var plate: Dictionary = (HeroSwitch.hero(id).get("menu", {}) as Dictionary).duplicate()
	plate.merge(renaming(id, with_flags).get("menu", {}), true)
	return plate
