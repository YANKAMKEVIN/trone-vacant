class_name BattleDifficulty
extends RefCounted
## Difficulté du combat (`data/battle/difficulte.json`) : « normale » (le jeu tel qu'équilibré) ou
## « histoire » (mode histoire, manque 9). Choisie dans les Réglages et gardée avec eux
## ([PlayerSettings], `user://reglages.json`), jamais dans la partie : elle se change à tout moment
## et vaut dès le combat suivant. Logique pure : la présentation lit ces règles, [Battle] garde
## l'id du combat en cours ([member Battle.difficulty]) et le bilan le recopie.
##   degats_recus    × dégâts des coups ennemis portés à l'équipe ([method apply]) ;
##   fenetres        × fenêtres de parade, d'esquive et de saut ([method window_scale]) ;
##   annonce         × élan lisible d'un coup ennemi ([method read_lead]) ;
##   apres_defaite   « recharger » (dernière sauvegarde) ou « reprendre » ([method resumes]) ;
##   pv_min_retour   part des PV rendue au moins à chaque membre après une défaite reprise.

const PATH: String = "res://data/battle/difficulte.json"
const NORMAL: String = "normale"
const STORY: String = "histoire"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func ids() -> Array[String]:
	var out: Array[String] = []
	for id: String in data().get("modes", {}):
		out.append(id)
	return out


static func default_id() -> String:
	return String(data().get("defaut", NORMAL))


## Règles du mode [param id] ; un id inconnu ou vide reprend le mode par défaut.
static func mode(id: String) -> Dictionary:
	var modes: Dictionary = data().get("modes", {})
	return modes.get(id, modes.get(default_id(), {}))


static func _number(id: String, key: String, fallback: float, low: float, high: float) -> float:
	var value: Variant = mode(id).get(key, fallback)
	if not (value is float or value is int) or not is_finite(float(value)):
		return fallback
	return clampf(float(value), low, high)


## Multiplicateur des dégâts ennemis reçus par l'équipe (borné à ]0 ; 1] : jamais plus dur).
static func damage_taken(id: String) -> float:
	return _number(id, "degats_recus", 1.0, 0.05, 1.0)


## Multiplicateur des fenêtres de défense (au moins 1 : jamais plus serré).
static func window_scale(id: String) -> float:
	return _number(id, "fenetres", 1.0, 1.0, 4.0)


## Multiplicateur de l'élan lisible avant un coup ennemi (au moins 1).
static func lead_scale(id: String) -> float:
	return _number(id, "annonce", 1.0, 1.0, 4.0)


## Élan lisible en secondes réelles : celui de `defense.json` ([param base_s] divisé par la
## vitesse, au moins [param min_s]), allongé par le mode [param id].
static func read_lead(id: String, base_s: float, min_s: float, speed: float) -> float:
	return maxf(base_s / maxf(speed, 0.01), min_s) * lead_scale(id)


## Vrai si une vraie défaite rend la main sur place, sans recharger la sauvegarde.
static func resumes(id: String) -> bool:
	return String(mode(id).get("apres_defaite", "recharger")) == "reprendre"


## Part des PV rendue au moins à chaque membre après une défaite reprise (0 à 1).
static func hp_floor(id: String) -> float:
	return _number(id, "pv_min_retour", 0.0, 0.0, 1.0)


## Pose le mode [param id] sur [param battle] (avant [method Battle.start]) : il garde l'id et ses
## coups ennemis portent moins. Un combat d'entraînement reste tel qu'écrit (son issue est jouée).
static func apply(battle: Battle, id: String) -> void:
	var chosen := id if (data().get("modes", {}) as Dictionary).has(id) else default_id()
	if battle.moments != null and battle.moments.training:
		chosen = default_id()
	battle.difficulty = chosen
	battle.enemy_damage *= damage_taken(chosen)


## Vrai si le bilan [param results] d'un combat est une vraie défaite (pas un entraînement) que
## la difficulté du combat fait reprendre sur place.
static func resumes_after(results: Dictionary) -> bool:
	return String(results.get("resultat", "")) == "defaite" \
		and not bool(results.get("entrainement", false)) \
		and resumes(String(results.get("difficulte", "")))
