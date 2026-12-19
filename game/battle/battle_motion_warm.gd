class_name BattleMotionWarm
extends RefCounted
## Prépare les gestes usuels pendant la construction de la scène, pas au premier contact.


static func prepare(battle: Battle, figures: Dictionary) -> void:
	var limit := int(BattleMotions.data().get("preparer_max", 3))
	for c in battle.fighters:
		if not c.active or not figures.has(c.uid):
			continue
		var ids: Array[String] = [c.strike_technique()]
		for id in c.techniques:
			if not id in ids and ids.size() < limit:
				ids.append(id)
		for id in ids:
			var gesture := BattleMotions.gesture(id, c.weapon, "melee")
			var usage := BattleMotions.usage(id, c.weapon, gesture)
			for child in (figures[c.uid] as Node3D).get_children():
				if child.has_method("prepare_combat"):
					child.call("prepare_combat", usage)
					if child is KameModel:
						BattleGuardPose.prepare(BattleGuardPose.usage_for(usage, child.player),
							child.player, child.skeleton)
		AuthoredCombat3D.initial(figures[c.uid], c)


## Toute la séquence est prête avant son horloge : aucun clip froid au milieu d'un duo.
static func action(d: BattleDirector, plan: Dictionary, actor: String,
		partner: String = "", targets: Array[String] = []) -> void:
	AuthoredCombat3D.context(d, actor, targets)
	var id := String(plan.get("technique", ""))
	SpearProjection3D.warm(d, actor, id)
	if plan.has("temps"):
		for beat: Dictionary in plan.temps:
			if not beat.has("geste"):
				continue
			for uid in d._who(String(beat.get("qui", "acteur")), actor, partner, targets):
				_prepare(d, uid, id, String(beat.geste), 0)
	else:
		var c := d.battle.find(actor)
		for k in clampi(int(plan.get("coups", 1)), 1, 5):
			var gesture := BattleMotions.gesture(id, c.weapon, String(plan.geste), k)
			_prepare(d, actor, id, gesture, k)


static func _prepare(d: BattleDirector, uid: String, id: String, gesture: String, beat: int) -> void:
	var f := d.stage.figure(uid)
	var c := d.battle.find(uid)
	if f == null or c == null:
		return
	var usage := BattleMotions.usage(id, c.weapon, gesture, beat)
	if not d.stage is BattleStage2D:
		var model := AuthoredCombat3D.body(f)
		if model != null:
			# L'action précédente a fini sa récupération : sa garde seule ne doit pas survivre
			# au changement de prise. ABORT est immédiat, contrairement à un fondu de sortie.
			model.tree.set("parameters/combat/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
		BattleEquipment.update(f, usage)
	for child in f.get_children():
		if child.has_method("prepare_combat"):
			child.call("prepare_combat", usage)
			if child is KameModel:
				var guard := AdultSpearDuel3D.guard_usage(d, uid, BattleGuardPose.usage_for(usage, child.player))
				child.set_battle_guard(AdultMasseDuel3D.guard_usage(d, uid, AdultSabreDuel3D.guard_usage(d, uid, guard)))
				# L'arbre a pu être évalué avant le tween qui termine le tour : appliquer
				# la nouvelle garde dans cette image, sans avancer le temps de l'animation.
				child.tree.advance(0.0)
			if BattleMotions.recipe(usage).has("retour"):
				child.call("prepare_combat", usage + ":retour")
