class_name BattleTricks
extends RefCounted
## Règles propres à une rencontre ou à un ennemi (dossier 06, les Lacs de Brume) [D] :
## - Brouillé (l'Aile de brume du Héron) : le prochain coup du combattant a `manque` de chances de
##   ne pas toucher ; l'effet part avec ce coup, touché ou non ;
## - disparaître (`disparait_tous` du profil : Owona dans la brume) : à la fin de chacun de ses N-ièmes
##   tours, il devient Voilé (on ne peut plus le viser, il frappe d'où l'on ne l'attend pas) ; la
##   Vision le voit quand même et le révèle ;
## - l'eau (`eau` de la rencontre : le sommet du Grand Puits) : un combattant renversé (coup qui
##   `renverse`) tombe à l'eau et perd son prochain tour.
## - le bois sacré en feu (`incendie` de la rencontre, dossier 08) : voir [ForestFire].

## Lien faible vers le combat (pas de cycle de références : le combat se libère seul).
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()
## Le combat se joue au bord de l'eau (`eau` de la rencontre).
var water: bool = false
## Le feu du bois sacré (inactif hors de la rencontre de Zoa au Bois sacré).
var fire: ForestFire
## Meute, rafale et aigles des Hautes Terres (dossier 10).
var highland: HighlandRules


func _init(battle: Battle, encounter: Dictionary) -> void:
	_ref = weakref(battle)
	water = bool(encounter.get("eau", false))
	fire = ForestFire.new(battle, encounter.get("incendie", {}))
	highland = HighlandRules.new(battle, encounter)


## Vrai si le coup de [param actor] manque (Brouillé) ; l'effet est consommé par tout coup offensif.
func misses(actor: Combatant, tech: Dictionary, events: Array[Dictionary]) -> bool:
	if not actor.has_effect("brouille") or not tech.has("puissance") \
			or String(tech.get("cible", "")).begins_with("allie") or String(tech.get("cible", "")) == "soi":
		return false
	_battle.status.remove(actor, "brouille", events)
	var chance := float(_battle.catalog.effect("brouille").get("manque", 0.5))
	if _battle.rng.randf() < chance:
		events.append({"type": "manque", "uid": actor.uid})
		return true
	return false


## Début du tour de [param c] : la rafale des Hautes Terres.
func on_turn(c: Combatant, events: Array[Dictionary]) -> void:
	highland.on_turn(c, events)


## Fin du tour de [param c] : celui qui disparaît se voile tous les N tours.
func on_turn_end(c: Combatant, events: Array[Dictionary]) -> void:
	fire.on_turn_end(events)
	if c.vanish_every > 1 and c.is_up() and c.turns_played % c.vanish_every == 0 \
			and not c.has_effect("voile"):
		_battle.status.apply(c, c, "voile", 1.0, events)
		events.append({"type": "disparait", "uid": c.uid})


## Repousse [param target] de [param amount] dans la file ; au bord de l'eau, un coup qui
## renverse ([param overturn] : la perche de Coumba, le crochet d'Owona) l'y fait tomber.
func knock_back(target: Combatant, amount: float, overturn: bool, events: Array[Dictionary]) -> void:
	if water and overturn:
		_battle.queue.push_back(target, _battle.catalog.rule_f("eau.retard", 1.0))
		events.append({"type": "a_l_eau", "uid": target.uid})
		return
	_battle.queue.push_back(target, amount)
	events.append({"type": "recul", "uid": target.uid})


## La Vision voit un ennemi Voilé ; le révéler lui ôte son Voile.
func unveil(target: Combatant, events: Array[Dictionary]) -> void:
	if target.side == Combatant.ENEMY and target.has_effect("voile"):
		_battle.status.remove(target, "voile", events)
