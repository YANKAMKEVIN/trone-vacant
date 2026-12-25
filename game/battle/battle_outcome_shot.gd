class_name BattleOutcomeShot
extends RefCounted
## Point 82 : la fin du combat a son plan. Victoire : les vainqueurs debout vus de profil, à
## hauteur d'homme (plan « victoire » ; un plan de face ferait traverser les corps à la caméra). Défaite : plongée sur
## l'équipe à terre (plan « chute »). Rien en 2D ni avec les mouvements réduits (la caméra
## reste alors au plan de base, comme [method BattleCamera.aim] le veut).


## Une conclusion écrite reprend directement le récit. Une vraie défaite garde son bilan.
static func quiet(battle: Battle, outcome: String) -> bool:
	var data: Dictionary = battle.catalog.encounters.get(battle.encounter_id, {})
	return bool(data.get("sortie_recit", false)) and (outcome == "victoire" \
		or (outcome == "defaite" and battle.moments.training))


## Plan et points (foyer, côté d'approche) pour l'issue [param outcome] ; {} si aucun.
static func plan(stage: BattleStage, battle: Battle, outcome: String) -> Dictionary:
	if quiet(battle, outcome) or battle.moments.training_stopped: return {}  # personne n’est tombé : pas de plan de chute
	var allies := _spots(stage, battle.side_of(Combatant.ALLY), true)
	var enemies := _spots(stage, battle.side_of(Combatant.ENEMY, true), false)
	if allies.is_empty():
		return {}
	if outcome == "victoire":
		var winners := _spots(stage, battle.side_of(Combatant.ALLY), false, true)
		if winners.is_empty() or enemies.is_empty():
			return {}
		return {"plan": "victoire", "foyer": _center(winners)}
	if outcome == "defaite":
		return {"plan": "chute", "foyer": _center(allies)}
	return {}


static func play(scene: BattleScene, outcome: String) -> void:
	if scene.director == null or scene.stage is BattleStage2D:
		return
	var shot := plan(scene.stage, scene.battle, outcome)
	if shot.is_empty():
		return
	scene.director.cam.aim(String(shot.plan), shot.foyer)


static func _spots(stage: BattleStage, fighters: Array[Combatant], present: bool,
		standing: bool = false) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for c in fighters:
		var figure := stage.figure(c.uid)
		if figure == null or (present and not c.active) or (standing and not c.is_fighting()):
			continue
		out.append(stage.home_of(c.uid).origin)
	return out


static func _center(points: Array[Vector3]) -> Vector3:
	var sum := Vector3.ZERO
	for p in points:
		sum += p
	return sum / maxf(1.0, float(points.size()))
