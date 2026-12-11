class_name PartyTeam
extends RefCounted
## L'équipe de la partie dans un combat de l'histoire (`rencontres.json` → `equipe_partie`) :
## le duel contre Essomba (dossier 11, section 6.5) se joue avec les compagnons que le joueur a
## gardés, pas avec une équipe écrite d'avance, puisque l'être cher peut être tombé à la brèche.
## - les actifs de la partie, dans l'ordre, puis ses remplaçants (au plus [constant RESERVE_MAX]) ;
## - `obligatoires` (identifiants) : toujours parmi les actifs (Kamé et Alma au duel) ; un
##   obligatoire absent de la partie est ajouté avec les réglages de `equipe` [D] ;
## - chaque compagnon garde son arme, sa posture et son imprégnation de la partie ; sans réglage,
##   ceux de `equipe` pour le même identifiant.
## Sans `equipe_partie` ou sans partie (simulation, tests), `equipe` est rendue telle quelle.
## Logique pure.

const RESERVE_MAX: int = 4
const KEYS: Array[String] = ["arme", "posture", "impregnation"]


static func entries(party: PartyState, encounter: Dictionary) -> Array[Dictionary]:
	var written: Array[Dictionary] = []
	for e: Dictionary in encounter.get("equipe", []):
		written.append(e.duplicate())
	if party == null or not bool(encounter.get("equipe_partie", false)):
		return written
	var defaults := {}
	for e in written:
		defaults[String(e["id"])] = e
	var active: Array[String] = party.active.duplicate()
	var reserve: Array[String] = party.reserve.duplicate()
	var required: Array[String] = []
	for id: Variant in encounter.get("obligatoires", []):
		required.append(String(id))
	for id in required:
		if id in active:
			continue
		reserve.erase(id)
		if active.size() >= PartyState.active_max():
			var out := _last_optional(active, required)
			active.erase(out)
			reserve.push_front(out)
		active.append(id)
	_order(active, required)
	var out: Array[Dictionary] = []
	for id in active:
		out.append(_entry(party, id, defaults))
	for id in reserve.slice(0, RESERVE_MAX):
		out.append(_entry(party, id, defaults))
	return out


static func _last_optional(active: Array[String], required: Array[String]) -> String:
	for i in range(active.size() - 1, -1, -1):
		if not active[i] in required:
			return active[i]
	return active[-1]


## Les obligatoires d'abord, dans l'ordre donné ; les autres gardent leur ordre.
static func _order(active: Array[String], required: Array[String]) -> void:
	var head: Array[String] = []
	for id in required:
		if id in active:
			head.append(id)
	var tail := active.filter(func(id: String) -> bool: return not id in required)
	active.assign(head + tail)


static func _entry(party: PartyState, id: String, defaults: Dictionary) -> Dictionary:
	var entry := {"id": id}
	var fallback: Dictionary = defaults.get(id, {})
	for key in KEYS:
		var value := String(party.member_value(id, key, ""))
		if value.is_empty():
			value = String(fallback.get(key, ""))
		if not value.is_empty():
			entry[key] = value
	return entry
