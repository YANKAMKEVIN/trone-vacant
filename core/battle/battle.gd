class_name Battle
extends RefCounted
## Un combat d'équipe au tour par tour, sans écran (dossier des systèmes v0). La présentation
## (`game/battle/`) appelle [method next_turn], montre la file ([method turn_order]), demande
## une décision au joueur (ou à [BattleAI]) et la passe à [method perform] ; chaque appel
## renvoie des événements à jouer. Même graine + mêmes décisions = même combat.

var catalog: BattleCatalog
var rng := RandomNumberGenerator.new()
var fighters: Array[Combatant] = []
var queue: TurnQueue
var status: BattleStatus
var resolver: BattleResolver
var targeting: BattleTargeting
var rules: BattleRules
var tricks: BattleTricks
## Esquive et parade du tour ennemi ([BattleDefense]).
var defense: BattleDefense
## Fuite vers une sortie, chaîne à faire tomber ([BattleObjective]) ; chefs qui frappent les
## premiers et changent de garde ([BattleBoss]).
var objective: BattleObjective
var boss: BattleBoss
## État de terrain du climat (Froid, Brume…) ; neutre par défaut ([method set_terrain]).
var terrain: BattleTerrain = BattleTerrain.new()
## Celui dont c'est le tour (null entre deux tours).
var current: Combatant = null
## "" tant que le combat dure, puis « victoire », « defaite » ou « fuite ».
var outcome: String = ""
var encounter_id: String = ""
var story: bool = false
var enemy_damage: float = 1.0  # × dégâts ennemis : `degats_ennemis` (rencontre, sinon règles)
var opening: String = "normal"
## Objets du sac : id → nombre.
var items: Dictionary = {}
## Faiblesses connues (comme un bestiaire) : profil → éléments.
var bestiary: Dictionary = {}
## Décisions prises, dans l'ordre (rejouables avec la même graine).
var log: Array[Dictionary] = []
## Dernière technique et cible de chacun (le curseur s'y ouvre).
var last_choice: Dictionary = {}
var turn_count: int = 0
## Recueillement : le combattant du tour n'a subi aucun coup depuis son tour précédent.
var focused: bool = false
## Moments écrits d'avance et combat imperdable (histoire).
var moments: BattleScript
## Systèmes que l'histoire n'a pas encore débloqués ([Unlocks]) : « defendre », « objets »,
## « changer », « posture.<id> », « arme.<id> », « impregnation.<id> ». Posé avant [method start].
var locked: Array[String] = []
## Niveau de chaque allié de l'équipe (id → niveau, [PartyState]) ; absent = `niveau` de
## l'entrée d'équipe, sinon `niveau_equipe` de la rencontre (simulation), sinon le profil.
var levels: Dictionary = {}
## Rangs de forge (id d'allié → {arme: multiplicateur de puissance}) ; posé avant [method start]
## par la présentation à partir de la partie ([ForgeRules]). Vide = aucune arme forgée.
var forge: Dictionary = {}
## Maîtrise (id d'allié → effets de [method Mastery.effects]) ; posée par [method apply_mastery].
var mastery: Dictionary = {}
## Techniques de province renforcées par l'Allégeance (id → multiplicateur de puissance) ;
## posé avant [method start] ([method ProvinceAllegiance.technique_mults]).
var technique_mults: Dictionary = {}
## Ennemis debout sur le terrain au plus (règle 8 du dossier des systèmes).
const MAX_ENEMIES: int = 4


## Combat de la rencontre [param id] (`rencontres.json`).
static func create(catalog_: BattleCatalog, id: String, seed_: int, opening_: String = "normal",
		bestiary_: Dictionary = {}, levels_: Dictionary = {}, team: Array = []) -> Battle:
	var data: Dictionary = catalog_.encounters.get(id, {})
	if not team.is_empty():  # l'équipe de la partie ([PartyTeam])
		data = data.duplicate()
		data["equipe"] = team
	var b := Battle.new()
	b.catalog = catalog_
	b.encounter_id = id
	b.story = bool(data.get("histoire", false))
	b.enemy_damage = float(data.get("degats_ennemis", catalog_.rule_f("degats_ennemis", 1.0)))
	b.opening = opening_
	b.rng.seed = seed_
	b.items = (data.get("objets", {}) as Dictionary).duplicate()
	b.bestiary = bestiary_.duplicate(true)
	b.levels = levels_.duplicate()
	b.status = BattleStatus.new(b)
	b.resolver = BattleResolver.new(b)
	b.targeting = BattleTargeting.new(b)
	b.rules = BattleRules.new(b)
	b.tricks = BattleTricks.new(b, data)
	b.defense = BattleDefense.new(b)
	b.objective = BattleObjective.new(b, data)
	b.boss = BattleBoss.new(b)
	# Une rencontre peut imposer son ouverture (l'embuscade de Modou, dossier 09).
	if data.has("ouverture"):
		b.opening = String(data["ouverture"])
	b._spawn(data)
	b.moments = BattleScript.new(b, data)
	b.queue = TurnQueue.new(catalog_, b.fighters, b.speed_of)
	# Terrain écrit par la rencontre (« terrain » : l'harmattan du toit de Massamba).
	if not String(data.get("terrain", "")).is_empty():
		b.set_terrain(BattleTerrain.make(ClimateCatalog.shared(), String(data["terrain"])))
	return b


## Pose les combattants dans la file ; renvoie l'événement de début.
func start() -> Array[Dictionary]:
	var events: Array[Dictionary] = [{"type": "debut", "ouverture": opening}]
	queue.start(opening)
	boss.on_start(events)
	terrain.on_start(self, events)
	status.sync_protection(events)
	return events


## Passe au prochain combattant qui peut agir (Brûlure, Paralysie et chutes sont joués en
## route). Après l'appel, [member current] attend une décision, ou [member outcome] est fixé.
func next_turn() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	while outcome.is_empty():
		var speeds := _speeds()
		var c := queue.pop_next()
		if c == null:
			break
		c.defending = false
		c.changed_this_turn.clear()
		focused = c.untouched
		c.untouched = true
		for id: String in c.cooldowns.keys():
			c.cooldowns[id] = maxi(0, int(c.cooldowns[id]) - 1)
		status.on_turn_start(c, events)
		if c.is_up() and c.has_effect("paralysie"):
			events.append({"type": "paralyse", "uid": c.uid})
			status.remove(c, "paralysie", events)
			c.turns_since_paralysis = 0
			status.on_turn_end(c, events)
			queue.after_action(c, "normal")
		elif c.is_up() and c.inert:
			queue.after_action(c, "normal")
		elif c.is_up():
			terrain.on_turn(self, c, events)
			tricks.on_turn(c, events)
			gain_energy(c, int(catalog.rule("energie.debut_tour", 10)) + rules.team_energy(c), events)
			current = c
			turn_count += 1
			events.append({"type": "tour", "uid": c.uid})
			moments.on_turn(turn_count, events)
			_rescale(speeds)
			return events
		_rescale(speeds)
		_check_end(events)
	_check_end(events)
	return events


## Joue la décision [param action] du combattant du tour. Une décision impossible renvoie un
## seul événement « refus » avec sa raison, et rien ne change. [param defense_] : esquive ou
## parade du joueur contre ce coup ennemi ([BattleDefense]), notée dans le journal.
func perform(action: BattleAction, defense_: String = "") -> Array[Dictionary]:
	var reason := rules.check(action)
	if not reason.is_empty():
		return [{"type": "refus", "raison": reason}]
	var c := current
	var events: Array[Dictionary] = []
	var speeds := _speeds()
	var veiled := c.has_effect("voile")
	defense.begin(defense_, action)
	resolver.timing_mult = BattleTiming.action_multiplier(self, action)
	var weight := rules.apply(c, action, events)
	defense.finish(c, events)
	log.append(action.to_dict() if defense_.is_empty() else action.to_dict().merged({"defense": defense_}))
	if action.kind == "fuir":
		outcome = "fuite"
		current = null
		events.append({"type": "fin", "resultat": outcome})
		return events
	if not rules.ends_turn(action):
		status.sync_protection(events)
		_rescale(speeds)
		return events
	if veiled and c.has_effect("voile") and not terrain.keeps_veil(c):
		status.remove(c, "voile", events)
	status.sync_protection(events)
	status.on_turn_end(c, events)
	c.turns_since_paralysis += 1
	c.turns_played += 1
	tricks.on_turn_end(c, events)
	objective.on_turn_end(c)
	queue.after_action(c, weight)
	_rescale(speeds)
	current = null
	_check_end(events)
	return events


## Les [param count] prochains à agir (identifiants), pour le bandeau du haut.
func turn_order(count: int = -1) -> Array[String]:
	var out: Array[String] = []
	var n := count if count > 0 else int(catalog.rule("file_apercu", 8))
	for c in queue.preview(n):
		out.append(c.uid)
	return out

func find(uid: String) -> Combatant:
	for c in fighters:
		if c.uid == uid:
			return c
	return null


func side_of(s: int, with_reserve: bool = false) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for c in fighters:
		if c.side == s and (c.active or with_reserve):
			out.append(c)
	return out


## Vrai si le système [param key] n'est pas encore débloqué par l'histoire.
func is_locked(key: String) -> bool:
	return key in locked


## Vitesse effective de [param c], posture d'équipe comprise.
func speed_of(c: Combatant) -> float:
	return c.speed(catalog, rules.team_speed(c))


## Le combattant en Garde du camp [param s] (qui protège le plus faible), ou null.
func guard_of(s: int) -> Combatant:
	for c in fighters:
		if c.side == s and c.is_fighting() \
				and bool((catalog.postures.get(c.posture, {}) as Dictionary).get(
					"protege_le_plus_faible", false)):
			return c
	return null


## Pose l'état de terrain [param t] (avant [method start]) : il fixe l'Énergie de départ.
func set_terrain(t: BattleTerrain) -> void:
	terrain = t
	for c in fighters:
		c.energy = t.start_energy(int(catalog.rule("energie.depart", 40)))


func gain_energy(c: Combatant, amount: int, events: Array[Dictionary]) -> void:
	var before := c.energy
	c.energy = clampi(c.energy + amount, 0, int(catalog.rule("energie.max", 100)))
	if c.energy != before:
		events.append({"type": "energie", "uid": c.uid, "montant": c.energy - before})


## [param by] appelle un renfort : le premier ennemi en réserve entre sur le terrain, s'il
## reste une place ; il joue bientôt (une demi-attente).
func call_reinforcement(by: Combatant, events: Array[Dictionary]) -> void:
	by.called = true
	var standing := side_of(Combatant.ENEMY).filter(func(c: Combatant) -> bool: return c.is_up())
	if standing.size() >= MAX_ENEMIES:
		return
	for c in side_of(Combatant.ENEMY, true):
		if not c.active and c.is_up():
			c.active = true
			c.ready_at = queue.now + queue.delay(c) * 0.5
			events.append({"type": "renfort", "uid": c.uid, "par": by.uid})
			return


## Une faiblesse touchée se révèle, puis reste connue.
func learn_weakness(target: Combatant, element: String, events: Array[Dictionary]) -> void:
	var known: Array = bestiary.get(target.base_id, [])
	if not known.has(element) and terrain.reveals_weakness(target):
		known.append(element)
		bestiary[target.base_id] = known
		events.append({"type": "faiblesse", "uid": target.uid, "element": element})


## Vision : toutes les faiblesses de [param target] se révèlent, et son coup préparé.
func reveal(target: Combatant, events: Array[Dictionary]) -> void:
	bestiary[target.base_id] = target.weaknesses.duplicate()
	var shown := {"type": "revele", "uid": target.uid, "faiblesses": target.weaknesses.duplicate()}
	# Vision lit aussi le coup qu'il prépare (dossier 02).
	if not target.cycle.is_empty():
		shown["prochaine"] = String(catalog.technique(String(target.cycle.get("technique", ""))).get("nom", ""))
		shown["dans"] = target.turns_to_cycle()
	events.append(shown)


## Faiblesses de [param c] que le joueur connaît.
func known_weaknesses(c: Combatant) -> Array:
	return bestiary.get(c.base_id, [])


## Bilan pour le monde : issue, état de l'équipe (les tombés se relèvent à 1 PV après une
## victoire), objets restants, bestiaire.
func results() -> Dictionary:
	var party: Array[Dictionary] = []
	var fallen: Array[String] = []
	for c in side_of(Combatant.ALLY, true):
		var hp := maxi(1, c.hp) if outcome == "victoire" else c.hp
		party.append({"id": c.base_id, "pv": hp, "pv_max": c.max_hp})
		if c.fell and not fallen.has(c.base_id):
			fallen.append(c.base_id)
	return {"resultat": outcome, "tours": turn_count, "equipe": party, "objets": items,
		"bestiaire": bestiary, "tombes": fallen, "decisions": log,
		"entrainement": moments.training, "experience": experience(), "rendus": surrendered()}


## Ennemis qui se sont rendus (déserteurs) : identifiants de profil, sans doublon.
func surrendered() -> Array[String]:
	var out: Array[String] = []
	for c in side_of(Combatant.ENEMY, true):
		if c.surrendered and not out.has(c.base_id):
			out.append(c.base_id)
	return out


## Expérience du combat : celle de chaque ennemi venu sur le terrain (`xp` de son profil, un
## renfort jamais appelé ne compte pas), seulement en victoire.
func experience() -> int:
	if outcome != "victoire" or objective.escaped:
		return 0
	var total := 0
	for c in side_of(Combatant.ENEMY):
		total += int((catalog.fighters.get(c.base_id, {}) as Dictionary).get("xp", 0))
	return total


func _spawn(data: Dictionary) -> void:
	var counts := {}
	for entry: Dictionary in data.get("ennemis", []):
		counts[entry["id"]] = int(counts.get(entry["id"], 0)) + 1
	var seen := {}
	var slot := 0
	for entry: Dictionary in data.get("equipe", []):
		var level := int(levels.get(entry["id"], entry.get("niveau", data.get("niveau_equipe", 0))))
		var c := Combatant.from_profile(entry["id"], catalog.fighters.get(entry["id"], {}),
			Combatant.ALLY, slot, level)
		c.active = slot < 4
		c.weapon = String(entry.get("arme", c.weapon))
		if not c.weapon.is_empty() and not c.weapon in c.weapons:
			c.weapons.append(c.weapon)  # arme prêtée pour ce combat (la torche de l'épreuve)
		c.posture = String(entry.get("posture", c.postures[0] if not c.postures.is_empty() else ""))
		c.imprint = String(entry.get("impregnation", ""))
		_add(c)
		slot += 1
	slot = 0
	for entry: Dictionary in data.get("ennemis", []):
		var id: String = entry["id"]
		var c := Combatant.from_profile(id, catalog.fighters.get(id, {}), Combatant.ENEMY, slot)
		c.row = String(entry.get("rang", "avant"))
		if bool(entry.get("inabattable", false)):
			c.min_hp = maxi(c.min_hp, 1)
		c.active = not bool(entry.get("renfort", false))
		if int(counts[id]) > 1:
			seen[id] = int(seen.get(id, 0)) + 1
			c.uid = "%s#%d" % [id, seen[id]]
			c.display_name += " " + "ABCD"[int(seen[id]) - 1]
		_add(c)
		slot += 1


## Applique la maîtrise de l'équipe ([method Mastery.team_effects]) aux alliés, avant
## [method start] : techniques ajoutées et caractéristiques ; la puissance des armes et
## l'imprégnation sont lues ensuite au coup ([BattleResolver]).
func apply_mastery(effects_: Dictionary) -> void:
	mastery = effects_.duplicate(true)
	for c in fighters:
		if c.is_ally() and mastery.has(c.base_id):
			c.apply_mastery(mastery[c.base_id])


func _add(c: Combatant) -> void:
	c.energy = int(catalog.rule("energie.depart", 40))
	fighters.append(c)


func _speeds() -> Dictionary:
	var out := {}
	for c in fighters:
		out[c] = speed_of(c)
	return out


## Toute vitesse qui a changé pendant l'action (Ralenti, Commandement) se voit dans la file.
func _rescale(before: Dictionary) -> void:
	for c: Combatant in before:
		queue.rescale(c, float(before[c]), speed_of(c))


func _check_end(events: Array[Dictionary]) -> void:
	if not outcome.is_empty():
		return
	boss.check(events)
	var scripted_win := moments.on_state(events)
	if scripted_win or objective.won() or side_of(Combatant.ENEMY).all(func(c: Combatant) -> bool: return not c.is_up()) \
			or moments.held(turn_count):
		outcome = "victoire"
	elif moments.lost:
		outcome = "defaite"
	elif side_of(Combatant.ALLY).all(func(c: Combatant) -> bool: return not c.is_up()):
		if not rules.bring_reserve(events) and not moments.before_defeat(events):
			outcome = "defaite"
	if not outcome.is_empty():
		current = null
		events.append({"type": "fin", "resultat": outcome})
