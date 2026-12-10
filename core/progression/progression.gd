class_name Progression
extends RefCounted
## Niveaux, expérience et maîtrise (dossier des systèmes v0, section Progression).
##
## Logique pure, sans écran. L'expérience totale d'un combattant est la seule valeur gardée
## (dans [PartyState]) ; le niveau et les points de maîtrise s'en déduisent. Les chiffres
## viennent de `data/progression/progression.json`.

const DATA_PATH: String = "res://data/progression/progression.json"

static var _shared: Progression = null

var max_level: int = 60
var curve_a: float = 30.0
var curve_b: float = 2.0
## Chapitre → niveau visé à sa fin.
var targets: Dictionary = {}
var catch_up: float = 2.0
var mastery_every: int = 2


## Règles du jeu, lues une fois.
static func shared() -> Progression:
	if _shared == null:
		_shared = from_dict(DataFile.load_dict(DATA_PATH))
	return _shared


static func from_dict(data: Dictionary) -> Progression:
	var p := Progression.new()
	p.max_level = maxi(1, int(data.get("niveau_max", 60)))
	var curve: Dictionary = data.get("courbe", {})
	p.curve_a = maxf(1.0, float(curve.get("a", 30.0)))
	p.curve_b = maxf(1.0, float(curve.get("b", 2.0)))
	var raw: Variant = data.get("niveaux_vises", {})
	if raw is Dictionary:
		for key: Variant in raw:
			p.targets[int(str(key))] = int(raw[key])
	p.catch_up = maxf(1.0, float(data.get("rattrapage", 2.0)))
	p.mastery_every = maxi(1, int(data.get("maitrise_tous", 2)))
	return p


## Expérience totale qu'il faut pour être au niveau [param level].
func xp_for(level: int) -> int:
	var l := clampi(level, 1, max_level)
	return roundi(curve_a * pow(l - 1, curve_b))


## Niveau atteint avec [param xp] d'expérience totale.
func level_of(xp: int) -> int:
	var level := 1
	while level < max_level and xp >= xp_for(level + 1):
		level += 1
	return level


## Part du niveau en cours déjà faite (0 à 1), pour la barre d'expérience.
func progress(xp: int) -> float:
	var level := level_of(xp)
	if level >= max_level:
		return 1.0
	var low := xp_for(level)
	return clampf(float(xp - low) / float(xp_for(level + 1) - low), 0.0, 1.0)


## Points de maîtrise gagnés au niveau [param level].
func mastery_points(level: int) -> int:
	return clampi(level, 1, max_level) / mastery_every


## Niveau visé à la fin du chapitre [param chapter] (le dernier connu au-delà).
func target(chapter: int) -> int:
	var best := 1
	var best_chapter := -1
	for c: int in targets:
		if c <= chapter and c > best_chapter:
			best_chapter = c
			best = targets[c]
	return best


## Expérience réellement gagnée par un combattant à [param xp] au chapitre [param chapter] :
## double (rattrapage) tant qu'il est sous le niveau visé du chapitre.
func gain(xp: int, amount: int, chapter: int) -> int:
	if amount <= 0:
		return 0
	var factor := catch_up if level_of(xp) < target(chapter) else 1.0
	return mini(roundi(amount * factor), xp_for(max_level) - xp)
