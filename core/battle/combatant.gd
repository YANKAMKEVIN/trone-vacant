class_name Combatant
extends RefCounted
## Un combattant pendant un combat : profil (données), état (PV, Énergie, effets, posture,
## arme, imprégnation) et place dans la file ([TurnQueue]). Aucune règle de résolution ici :
## seulement les caractéristiques effectives, qui dépendent des effets et des postures.

## Camps.
const ALLY: int = 0
const ENEMY: int = 1

## Identifiant unique dans le combat (« kame », « garde_essomba#2 »).
var uid: String = ""
## Profil dans `combattants.json`.
var base_id: String = ""
var display_name: String = ""
## Niveau (caractéristiques du profil et croissance, [Progression]).
var level: int = 1
## Image du médaillon de la file des tours (res://) ; vide = l'initiale.
var portrait: String = ""
var side: int = ALLY
## Ordre d'affichage dans son camp (0 = premier).
var slot: int = 0
## « avant » ou « arriere » : le second rang n'est atteint que par les coups à portée.
var row: String = "avant"
var active: bool = true
var stats: Dictionary = {}
var hp: int = 0
var max_hp: int = 0
var energy: int = 0
## id d'effet → { turns, amount, source, partner }.
var effects: Dictionary = {}
var weapons: Array[String] = []
var weapon: String = ""
var postures: Array[String] = []
var posture: String = ""
var imprint: String = ""
var imprints: Array[String] = []
var techniques: Array[String] = []
var traits: Array[String] = []
var weaknesses: Array[String] = []
var resistances: Array[String] = []
var ordinary: bool = false
## Technique de FRAPPER d'un ennemi (les héros frappent avec leur arme).
var strike_id: String = ""
## Instant (dans la file) où il agit de nouveau.
var ready_at: float = 0.0
var defending: bool = false
## Tours joués depuis la dernière Paralysie (immunité tant qu'il n'en a pas joué assez).
var turns_since_paralysis: int = 99
## Recueillement d'Alma : aucun coup subi depuis son dernier tour.
var untouched: bool = true
## PV en dessous desquels il ne descend pas (1 = on ne peut pas l'abattre : le léopard des brumes).
var min_hp: int = 0
## Il est tombé au moins une fois pendant ce combat (relevé ou non).
var fell: bool = false
## Recharge des attaques liées : id → tours restants.
var cooldowns: Dictionary = {}
var turns_played: int = 0
## Changements libres déjà faits ce tour (posture, arme…), quand ils ne prennent pas le tour.
var changed_this_turn: Dictionary = {}
## Effets de maîtrise de ce combattant ([method apply_mastery]) ; vide pour un ennemi.
var mastery: Dictionary = {}
## Coup préparé (`cycle` du profil, ennemis) : {tous: N, technique: id} : la technique part à
## chaque N-ième tour du combattant ; Vision le révèle (dossier 02 : le Traqueur Owona).
var cycle: Dictionary = {}
## Se rend sous cette part de ses PV (déserteurs : 0,25) ; 0 = se bat jusqu'au bout.
var surrender_at: float = 0.0
var surrendered: bool = false
## Appelle un renfort (le premier ennemi en réserve) sous cette part de ses PV, une fois.
var reinforce_at: float = 0.0
var called: bool = false
## Disparaît (Voilé) à la fin de chacun de ses N-ièmes tours (`disparait_tous`, [BattleTricks]).
var vanish_every: int = 0
## Ne joue jamais (`inerte` : les treuils de la chaîne, dossier 09) : son tour passe.
var inert: bool = false
## Frappe le premier (`premier`), phases (`phases`) et phase en cours ; vise l'allié le plus
## faible après un changement de garde ([BattleBoss], Modou).
var first_strike: bool = false
var phases: Array = []
var phase: int = 0
var focus_weakest: bool = false
## Protégé de la prochaine montée de la crue (Remous d'Ekwalla, [BattleTerrain]).
var flood_guard: bool = false
## Meute (`meute` du profil : {seuil, degats}, les lycaons des neiges) et cible préférée (`vise` :
## « fragile », les aigles noirs), [HighlandRules].
var pack: Dictionary = {}
var aim: String = ""


## Combattant du profil [param profile] ; [param level_] > 0 : ses caractéristiques suivent la
## croissance du profil (`croissance`, par niveau au-delà de `niveau`) ; 0 = le niveau du profil.
static func from_profile(id: String, profile: Dictionary, side_: int, index: int,
		level_: int = 0) -> Combatant:
	var c := Combatant.new()
	c.base_id = id
	c.uid = id
	c.side = side_
	c.slot = index
	c.display_name = HeroNames.name_of(id, String(profile.get("nom", id)))
	c.portrait = String(profile.get("portrait", ""))
	c.level = maxi(1, int(profile.get("niveau", 1)))
	c.stats = (profile.get("stats", {}) as Dictionary).duplicate()
	if level_ > 0 and level_ != c.level:
		c.stats = grown_stats(profile, level_)
		c.level = level_
	c.max_hp = int(c.stats.get("pv", 1))
	c.hp = c.max_hp
	c.weapons.assign(profile.get("armes", []))
	c.weapon = c.weapons[0] if not c.weapons.is_empty() else ""
	c.postures.assign(profile.get("postures", []))
	c.techniques.assign(profile.get("techniques", []))
	c.imprints.assign(profile.get("impregnations", []))
	c.traits.assign(profile.get("traits", []))
	c.weaknesses.assign(profile.get("faiblesses", []))
	c.resistances.assign(profile.get("resistances", []))
	c.ordinary = bool(profile.get("ordinaire", false))
	c.strike_id = String(profile.get("frapper", ""))
	c.surrender_at = float(profile.get("reddition", 0.0))
	c.reinforce_at = float((profile.get("renfort", {}) as Dictionary).get("seuil", 0.0)) \
		if profile.get("renfort") is Dictionary else 0.0
	if profile.get("cycle") is Dictionary and int(profile.cycle.get("tous", 0)) > 1:
		c.cycle = (profile.cycle as Dictionary).duplicate()
	c.vanish_every = int(profile.get("disparait_tous", 0))
	c.inert = bool(profile.get("inerte", false))
	c.first_strike = bool(profile.get("premier", false))
	c.phases = (profile.get("phases", []) as Array).duplicate(true)
	c.pack = (profile.get("meute", {}) as Dictionary).duplicate()
	c.aim = String(profile.get("vise", ""))
	# Plancher de PV (Modou à l'embuscade ne descend pas sous la moitié, dossier 09).
	c.min_hp = roundi(c.max_hp * float(profile.get("plancher", 0.0)))
	return c


## Nombre de ses tours avant le coup préparé (1 = son prochain tour), 0 sans [member cycle].
func turns_to_cycle() -> int:
	if cycle.is_empty():
		return 0
	var every := int(cycle.get("tous", 0))
	return (every - (turns_played + 1) % every) % every + 1


## Vrai si le tour en cours de ce combattant est celui du coup préparé.
func cycle_due() -> bool:
	return not cycle.is_empty() and (turns_played + 1) % int(cycle.get("tous", 1)) == 0


## Caractéristiques du profil au niveau [param level_] : `stats` (au `niveau` du profil) plus
## `croissance` par niveau d'écart, arrondies, jamais sous 1.
static func grown_stats(profile: Dictionary, level_: int) -> Dictionary:
	var base: Dictionary = profile.get("stats", {})
	var growth: Dictionary = profile.get("croissance", {})
	var steps := level_ - maxi(1, int(profile.get("niveau", 1)))
	var out := {}
	for key: String in base:
		out[key] = maxi(1, roundi(float(base[key]) + float(growth.get(key, 0.0)) * steps))
	return out


func is_ally() -> bool:
	return side == ALLY


func is_up() -> bool:
	return hp > 0


## Debout et sur le terrain (pas en réserve).
func is_fighting() -> bool:
	return active and hp > 0


func has_effect(id: String) -> bool:
	return effects.has(id)


func stat(name: String) -> float:
	return float(stats.get(name, 0))


func hp_ratio() -> float:
	return float(hp) / float(maxi(1, max_hp))


## Défense effective : posture, Armure brisée.
func defense(catalog: BattleCatalog) -> float:
	var mult := 1.0 + float(_posture_data(catalog).get("defense", 0.0))
	if has_effect("armure_brisee"):
		mult += float(catalog.effect("armure_brisee").get("defense", 0.0))
	return stat("defense") * maxf(0.1, mult)


## Vitesse effective : Ralenti, et Commandement d'un allié ([param team_speed] = bonus d'équipe).
func speed(catalog: BattleCatalog, team_speed: float) -> float:
	var mult := 1.0 + team_speed
	if has_effect("ralenti"):
		mult += float(catalog.effect("ralenti").get("vitesse", 0.0))
	return maxf(1.0, stat("vitesse") * maxf(0.1, mult))


## Maîtrise ([Mastery]) : techniques en plus, caractéristiques augmentées de leur part (PV
## pleins compris) ; [member mastery] garde le reste pour les coups (arme, imprégnation).
func apply_mastery(e: Dictionary) -> void:
	mastery = e
	for t: Variant in e.get("techniques", []):
		if not str(t) in techniques:
			techniques.append(str(t))
	var raw: Dictionary = e.get("stats", {})
	for s: String in raw:
		if stats.has(s):
			stats[s] = roundi(float(stats[s]) * (1.0 + float(raw[s])))
	max_hp = int(stats.get("pv", max_hp))
	hp = max_hp


## Part en plus de la maîtrise pour l'imprégnation portée : « chance » ou « degats ».
func imprint_mastery(key: String) -> float:
	var imps: Dictionary = mastery.get("impregnations", {})
	return float((imps.get(imprint, {}) as Dictionary).get(key, 0.0))


## Bonus de dégâts de la posture et de l'imprégnation (additionnés, en part : 0,25 = +25 %).
func damage_bonus(catalog: BattleCatalog) -> float:
	var bonus := float(_posture_data(catalog).get("degats", 0.0))
	bonus += float((catalog.imprints.get(imprint, {}) as Dictionary).get("degats", 0.0))
	if not imprint.is_empty():
		bonus += imprint_mastery("degats")
	return bonus


## Technique de FRAPPER : celle de l'arme portée, sinon celle du profil.
func strike_technique() -> String:
	return "frapper_" + weapon if not weapon.is_empty() else strike_id


## Élément de ses coups d'arme (imprégnation), ou "".
func weapon_element(catalog: BattleCatalog) -> String:
	return String((catalog.imprints.get(imprint, {}) as Dictionary).get("element", ""))


func _posture_data(catalog: BattleCatalog) -> Dictionary:
	return catalog.postures.get(posture, {})
