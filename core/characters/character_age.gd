class_name CharacterAge
extends RefCounted
## L’âge des figures déclarées, dont les jumeaux : enfants de 12 ans au prologue, au chapitre 1 (Kamé) et au
## chapitre 3 (Sika) ; adultes de 19 ans après le saut de sept ans de chacun, jusqu'à la fin.
## Logique pure, sans écran : rend l'identifiant de figure à montrer (`data/personnages/ages.json`).
## Le jeu ([CharacterModel], [Locomotion]) garde l'enfant tant que le modèle adulte manque.
##
## [member HeroNames.flags] est le dictionnaire de drapeaux de la partie en cours (posé par
## l'autoload Saves) ; c'est la valeur par défaut de [param flags].

const PATH: String = "res://data/personnages/ages.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Réglages d'âge de la figure d'enfant [param figure] ({} si elle ne grandit pas).
static func entry(figure: String) -> Dictionary:
	var found: Variant = (data().get("figures", {}) as Dictionary).get(figure, {})
	return found if found is Dictionary else {}


## Vrai si [param figure] a passé son saut de sept ans avec [param flags].
static func is_adult(figure: String, flags: Dictionary = HeroNames.flags) -> bool:
	var flag := String(entry(figure).get("drapeau", ""))
	return not flag.is_empty() and bool(flags.get(flag, false))


## Figure à montrer : l'adulte de [param figure] après son saut, sinon [param figure] elle-même.
static func figure_of(figure: String, flags: Dictionary = HeroNames.flags) -> String:
	if not is_adult(figure, flags):
		return figure
	var adult := String(entry(figure).get("adulte", ""))
	return adult if not adult.is_empty() else figure


## Figure d'enfant portée par le héros jouable [param hero] ("" si aucune ne grandit).
static func figure_of_hero(hero: String) -> String:
	if hero.is_empty(): return ""
	var figures: Dictionary = data().get("figures", {})
	for figure: String in figures:
		if String((figures[figure] as Dictionary).get("heros", "")) == hero:
			return figure
	return ""


## Vrai si le héros jouable [param hero] est adulte avec [param flags].
static func hero_is_adult(hero: String, flags: Dictionary = HeroNames.flags) -> bool:
	var figure := figure_of_hero(hero)
	return not figure.is_empty() and is_adult(figure, flags)


## Hauteur de [param figure] (mètres) : `taille_adulte` après son saut, sinon [param child].
static func height_of(figure: String, child: float, flags: Dictionary = HeroNames.flags) -> float:
	if not is_adult(figure, flags):
		return child
	return float(entry(figure).get("taille_adulte", child))
