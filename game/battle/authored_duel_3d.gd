class_name AuthoredDuel3D
extends RefCounted
## Lecture de l'estoc : profil plus bas et contact bref, sans masquer le manche.


static func initial(stage: BattleStage, battle: Battle) -> void:
	initial_guard(stage, battle)
	AdultSpearDuel3D.initial(stage, battle)
	AdultSabreDuel3D.initial(stage, battle)
	AdultMasseDuel3D.initial(stage, battle)


static func basic(d: BattleDirector, actor: String) -> bool:
	return d._motion_id == "frapper_lance" \
		and not AuthoredCombat3D.spec(d, actor, "estoc").is_empty()


## Le garde du duel attend avec son arme prête, pas avec le repos de conversation.
static func initial_guard(stage: BattleStage, battle: Battle) -> void:
	if stage is BattleStage2D or battle.side_of(Combatant.ALLY).size() != 1 \
			or battle.side_of(Combatant.ENEMY).size() != 1:
		return
	if AuthoredCombat3D.body(stage.figure(battle.side_of(Combatant.ALLY)[0].uid)) == null:
		return
	var guard: Combatant = battle.side_of(Combatant.ENEMY)[0]
	if guard.base_id != "garde_essomba":
		return
	for child in stage.figure(guard.uid).get_children():
		if child is CharacterModel:
			var hero := AuthoredCombat3D.body(stage.figure(battle.side_of(Combatant.ALLY)[0].uid))
			var adult := str(hero.player.get_meta("figure_originale",""))=="kame_adulte"
			child.set_battle_guard(GuardLivingDuel3D.prepare(child) if adult else
				str(BattleSettings.presentation().duel_lance.garde_usage))


static func plan(d: BattleDirector, value: Dictionary, actor: String) -> Dictionary:
	if not basic(d, actor) and not AdultSpearDuel3D.attacks(d, actor, str(value.geste)):
		return value
	var result := value.duplicate(true)
	result.camera = "duel_lance"
	if AdultSpearDuel3D.attacks(d, actor, str(value.geste)):
		var profile: Dictionary = AdultSpearAttacks3D.data()[d._motion_id]
		for key: String in ["camera", "impact", "zone"]:
			result[key] = profile[key].duplicate(true) if profile[key] is Array else profile[key]
	return result


static func guard_basic(d: BattleDirector, actor: String) -> bool:
	return not d.stage is BattleStage2D and d._motion_id == "frapper_garde" \
		and d.battle.find(actor).base_id == "garde_essomba" \
		and d.battle.side_of(Combatant.ALLY).size() == 1 and d.battle.side_of(Combatant.ENEMY).size() == 1 \
		and AuthoredCombat3D.body(d.stage.figure(d.battle.side_of(Combatant.ALLY)[0].uid)) != null


static func contact(d: BattleDirector, actor: String, target: String) -> bool:
	if not basic(d, actor) and not guard_basic(d, actor):
		return false
	var colors: Dictionary = BattleSettings.presentation().duel_lance
	var color := Color(str(colors.couleur_contact_garde if guard_basic(d, actor) else colors.couleur_contact))
	d.fx.spawn("contact_lance", d._feet(target), color, d._height(target))
	return true


static func framing(stage: BattleStage, battle: Battle, value: Dictionary) -> Dictionary:
	if stage is BattleStage2D or battle.side_of(Combatant.ALLY).size() != 1 \
			or battle.side_of(Combatant.ENEMY).size() != 1 \
			or AuthoredCombat3D.body(stage.figure(battle.side_of(Combatant.ALLY)[0].uid)) == null:
		return value
	var enemy := stage.figure(battle.side_of(Combatant.ENEMY)[0].uid)
	var skeleton := BattleEquipment.skeleton_of(enemy)
	if skeleton == null or DialoguePose.bone_of(skeleton, "Spine2") < 0 \
			or float(enemy.get_meta("taille", 0.0)) < 1.0:
		return value
	var result := value.duplicate(true)
	result.merge(value.get("duel_lance", {}), true)
	var hero := battle.side_of(Combatant.ALLY)[0]
	var lead := BattleFraming.body(stage.home_of(hero.uid).origin,
		float(stage.figure(hero.uid).get_meta("taille")))
	var other := BattleFraming.body(stage.home_of(battle.side_of(Combatant.ENEMY)[0].uid).origin,
		float(enemy.get_meta("taille")))
	result.biais_deg = BattleDecorSight.angle(stage, lead, other, result)
	result.tour.biais_deg = result.biais_deg
	return result


static func finish(d: BattleDirector,uid: String) -> bool:
	if not await AuthoredCombat3D.finish(d,uid): return false
	if not await AdultSpearDuel3D.finish(d,uid): return false
	return await GuardLivingDuel3D.finish(d,uid)
