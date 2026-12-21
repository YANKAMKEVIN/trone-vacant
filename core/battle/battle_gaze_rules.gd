class_name BattleGazeRules
extends RefCounted
## Qui regarde qui pendant un combat (point 13 du programme : regards tournés vers la cible ou
## la menace). Logique pure : chaque combattant debout reçoit l'identifiant de celui qu'il
## regarde, ou "" pour garder le regard de son clip.
##
## Pendant une action : l'acteur garde son geste (son clip vise déjà sa cible), sauf si
## [param actor_looks] le fait regarder sa première cible ; tous les autres suivent l'acteur.
## Entre deux actions : chacun surveille l'adversaire debout le plus proche (la menace).
## Un combattant à terre ou absent n'est jamais dans le résultat, et personne ne le regarde.

## [param fighters] : tableaux {uid, ally, up} ; [param targets] : cibles de l'action.
static func during_action(fighters: Array[Dictionary], actor: String, targets: Array[String],
		actor_looks: bool = false) -> Dictionary:
	var standing := _standing(fighters)
	var out := {}
	if not standing.has(actor):
		return idle(fighters, {})
	for uid: String in standing:
		if uid != actor:
			out[uid] = actor
			continue
		out[uid] = ""
		if actor_looks:
			for target in targets:
				if target != actor and standing.has(target):
					out[uid] = target
					break
	return out


## [param spots] : uid → position au sol (Vector3) ; sans position, le premier adversaire debout.
static func idle(fighters: Array[Dictionary], spots: Dictionary) -> Dictionary:
	var standing := _standing(fighters)
	var out := {}
	for uid: String in standing:
		var best := ""
		var score := INF
		for other: String in standing:
			if bool(standing[other]) == bool(standing[uid]):
				continue
			var distance := 0.0
			if spots.has(uid) and spots.has(other):
				distance = (spots[uid] as Vector3).distance_squared_to(spots[other] as Vector3)
			if distance < score:
				score = distance
				best = other
		out[uid] = best
	return out


## uid → camp (vrai : allié) des combattants debout, dans l'ordre reçu.
static func _standing(fighters: Array[Dictionary]) -> Dictionary:
	var out := {}
	for f in fighters:
		if bool(f.get("up", false)):
			out[String(f.uid)] = bool(f.get("ally", false))
	return out
