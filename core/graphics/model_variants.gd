class_name ModelVariants
extends RefCounted
## Deux versions d'un même modèle 3D de personnage (LOD d'asset, décision de Kevin du
## 15 décembre : les téléphones haut de gamme ne sont plus bridés par le S21).
## - `<nom>.glb` : version allégée, celle de `data/personnages/modeles.json` (S21, niveaux moyen
##   et bas) ;
## - `<nom>_haut.glb` : version détaillée posée à côté (S23 à S25, ordinateur), mêmes os et mêmes
##   animations (contrôlé par `tools/check_characters.py`).
## Le niveau de graphismes dit laquelle charger (`modeles` dans `data/graphics/tiers.json`) ;
## sans version haute, l'allégée. Logique pure : le niveau courant est lu par l'appelant.

const HIGH_SUFFIX: String = "_haut"
const HIGH: String = "haut"
const LIGHT: String = "leger"
## Valeurs admises de `modeles` dans un niveau de graphismes.
const DETAILS: Array[String] = [LIGHT, HIGH]


## Chemin de la version détaillée de [param path] (`kame.glb` → `kame_haut.glb`), "" sans chemin.
static func high_path(path: String) -> String:
	if path.is_empty() or path.get_extension().is_empty():
		return ""
	return "%s%s.%s" % [path.get_basename(), HIGH_SUFFIX, path.get_extension()]


## Vrai si [param path] désigne déjà une version détaillée.
static func is_high(path: String) -> bool:
	return path.get_basename().ends_with(HIGH_SUFFIX)


## Modèle à charger pour [param path] au détail [param detail] : la version haute si le niveau la
## demande et qu'elle existe ([param exists], `ResourceLoader.exists` par défaut), sinon [param path].
static func pick(path: String, detail: String, exists: Callable = Callable()) -> String:
	if detail != HIGH or path.is_empty() or is_high(path):
		return path
	var high := high_path(path)
	var found: bool = exists.call(high) if exists.is_valid() else ResourceLoader.exists(high)
	return high if found else path
