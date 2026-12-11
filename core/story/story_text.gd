class_name StoryText
extends RefCounted
## Les répliques qui nomment quelqu'un choisi par la partie (chapitre 14 : l'être cher, qui
## dépend des loyautés) : `{nom:<drapeau>}` dans un texte devient le nom affiché du personnage
## dont l'identifiant est la valeur du drapeau (« quelqu'un » si le drapeau est vide).
## Logique pure ; [param display] rend le nom d'un identifiant (StoryCatalog.display_name).

## Personne de nommé (traduit à l'affichage par I18n.t).
const NOBODY: String = "quelqu'un"

static var _pattern: RegEx


static func fill(text: String, flags: Dictionary, display: Callable) -> String:
	if not text.contains("{nom:"):
		return text
	if _pattern == null:
		_pattern = RegEx.create_from_string("\\{nom:([^}]+)\\}")
	var out := text
	for m in _pattern.search_all(text):
		var id := str(flags.get(m.get_string(1), ""))
		var name := I18n.t("quelqu'un") if id.is_empty() else str(display.call(id))
		out = out.replace(m.get_string(0), name)
	return out


## Nom affiché de [param id] : un personnage du récit, sinon un combattant (« tidiane_guerrier »
## est Tidiane), sinon l'identifiant.
static func person(id: String, catalog: StoryCatalog) -> String:
	if catalog != null and catalog.characters.has(id):
		return catalog.display_name(id)
	var profile: Variant = BattleCatalog.shared().fighters.get(id)
	if profile is Dictionary:
		return HeroNames.name_of(id, str((profile as Dictionary).get("nom", id)))
	return id
