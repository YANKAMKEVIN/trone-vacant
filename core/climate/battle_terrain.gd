class_name BattleTerrain
extends RefCounted
## L'état de terrain d'un combat (« Climats et milieux » v1, section 7, validé par Kevin le
## 9 décembre) : Froid, Brume, Harmattan… Un seul par combat, il touche les deux camps et ne
## fait que changer des nombres du combat existant (Énergie de départ, dégâts des tirs, chances
## et durées d'effets, soins, file des tours). Sans état, chaque méthode est neutre.
##
## Le combat le reçoit par [method Battle.set_terrain] avant [method Battle.start].

## Identifiant de l'état actif ("" = aucun).
var id: String = ""
var data: Dictionary = {}
## Tours joués depuis le début (tous combattants confondus).
var turns: int = 0
## Un tour de table = autant de tours que de combattants sur le terrain au début.
var round_length: int = 1
## Pénombre : coups reçus par combattant (uid → nombre).
var _hits: Dictionary = {}
## Feu de berger (dossier 10) : le camp qu'il réchauffe (−1 = aucun) et jusqu'à quel tour.
var fire_side: int = -1
var fire_until: int = 0


## L'état [param state_id] du catalogue ; annulé par un feu proche si l'état le prévoit.
## Un combat de l'histoire imperdable n'en reçoit pas (c'est à l'appelant de ne pas en donner).
static func make(catalog: ClimateCatalog, state_id: String, near_fire: bool = false) -> BattleTerrain:
	var t := BattleTerrain.new()
	var d := catalog.state(state_id)
	if d.is_empty() or (near_fire and bool(d.get("annule_pres_du_feu", false))):
		return t
	t.id = state_id
	t.data = d
	return t


func is_active() -> bool:
	return not id.is_empty()


## Nom à afficher (icône et mot à l'entrée du combat).
func display_name(lang: String = "fr") -> String:
	return String((data.get("nom", {}) as Dictionary).get(lang, id))


func start_energy(default: int) -> int:
	return int(data.get("energie_depart", default))


## Début du combat : annonce, longueur du tour de table, effet posé à tous (Marais).
func on_start(battle: Battle, events: Array[Dictionary]) -> void:
	if not is_active():
		return
	var fighting := _fighting(battle)
	round_length = maxi(1, fighting.size())
	events.append({"type": "terrain", "etat": id, "nom": display_name()})
	var start: Dictionary = data.get("debut_effet", {})
	if not start.is_empty():
		for c in fighting:
			battle.status.apply(null, c, String(start["id"]), 1.0, events,
				{"turns": int(start.get("tours", 1))})


## Début du tour de [param c] : compte les tours et déclenche la pulsation (rafale, crue).
func on_turn(battle: Battle, c: Combatant, events: Array[Dictionary]) -> void:
	if not is_active():
		return
	turns += 1
	var pulse: Dictionary = data.get("pulsation", {})
	if pulse.is_empty() or turns % (int(pulse.get("tous_les", 3)) * round_length) != 0:
		return
	events.append({"type": "terrain_pulsation", "etat": id})
	var effect := String(pulse.get("effet", "ralenti"))
	var extra := {"turns": int(pulse.get("tours", 1))}
	for f in _fighting(battle):
		if pulse.has("porteurs") and f.imprint == String(pulse["porteurs"]):
			if f != c:
				battle.queue.pull_forward(f, float(pulse.get("avance", 0.5)))
				events.append({"type": "avance", "uid": f.uid})
			continue
		if pulse.has("rang") and f.row != String(pulse["rang"]):
			continue
		if pulse.has("sauf") and f.imprint == String(pulse["sauf"]):
			continue
		if f.flood_guard:
			# Le Remous d'Ekwalla a brisé le courant devant lui : cette montée-ci l'épargne.
			f.flood_guard = false
			events.append({"type": "protege_crue", "uid": f.uid})
			continue
		battle.status.apply(null, f, effect, 1.0, events, extra)


## Tours avant la prochaine pulsation (0 = pas de pulsation), pour le compte à rebours.
func turns_to_pulse() -> int:
	var pulse: Dictionary = data.get("pulsation", {})
	if pulse.is_empty():
		return 0
	var period := int(pulse.get("tous_les", 3)) * round_length
	return period - turns % period


## Multiplicateur des dégâts de [param tech] lancé par [param attacker].
func damage_mult(attacker: Combatant, tech: Dictionary, element: String) -> float:
	var mult := 1.0
	if bool(tech.get("tir", false)):
		mult *= float(data.get("tir_degats", 1.0))
	mult *= float((data.get("element_degats", {}) as Dictionary).get(element, 1.0))
	return mult


## Chance de poser l'effet [param effect_id] (plafonnée à 1).
func effect_chance(effect_id: String, chance: float) -> float:
	if chance >= 1.0:
		return chance
	return minf(1.0, chance * float((data.get("chance_mult", {}) as Dictionary).get(effect_id, 1.0)))


## Tours (ou, pour Voilé, actions) de plus pour l'effet [param effect_id].
func duration_bonus(effect_id: String) -> int:
	return int((data.get("duree_bonus", {}) as Dictionary).get(effect_id, 0))


## Multiplicateur d'un soin : voie de la technique (Source), soins reçus (Nuit glacée), sauf
## pour [param target] réchauffé par un Feu de berger.
func heal_mult(tech: Dictionary, target: Combatant = null) -> float:
	var voie := String(tech.get("voie", ""))
	return float((data.get("voies", {}) as Dictionary).get(voie, 1.0)) \
		* (1.0 if warmed(target) else float(data.get("soins_recus", 1.0)))


func shield_mult(target: Combatant = null) -> float:
	return 1.0 if warmed(target) else float(data.get("bouclier", 1.0))


## Feu de berger allumé par le camp [param side] : l'état l'épargne pendant [param rounds]
## tours de table.
func light_fire(side: int, rounds: int) -> void:
	fire_side = side
	fire_until = turns + rounds * round_length


## Vrai si [param c] se tient près d'un Feu de berger encore allumé.
func warmed(c: Combatant) -> bool:
	return c != null and c.side == fire_side and turns < fire_until


## Brume : un tir ne vise le second rang que sur une cible connue (révélée, bestiaire).
func can_shoot(battle: Battle, tech: Dictionary, target: Combatant) -> bool:
	if not bool(tech.get("tir", false)) or bool(data.get("tir_second_rang", true)):
		return true
	return target.row != "arriere" or battle.bestiary.has(target.base_id)


## Voilé consommé par une action : la Brume le garde une action de plus.
func keeps_veil(c: Combatant) -> bool:
	var entry: Dictionary = c.effects.get("voile", {})
	var left := int(entry.get("restant", 0))
	if left <= 0:
		return false
	entry["restant"] = left - 1
	return true


## Pénombre : la faiblesse de [param target] ne se révèle qu'au N-ième coup reçu.
func reveals_weakness(target: Combatant) -> bool:
	var needed := int(data.get("faiblesse_au_coup", 1))
	if needed <= 1:
		return true
	_hits[target.uid] = int(_hits.get(target.uid, 0)) + 1
	return int(_hits[target.uid]) >= needed


static func _fighting(battle: Battle) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for f in battle.fighters:
		if f.is_fighting():
			out.append(f)
	return out
