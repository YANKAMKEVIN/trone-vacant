class_name AdultSpearDuel3D
extends RefCounted
## Périmètre strict du duel demandé : adulte réel, lance, un garde humain, pas la 2D ni les groupes.

static func matches(stage: BattleStage,battle: Battle,uid: String="kame") -> bool:
	if stage is BattleStage2D or stage.rooted(uid): return false
	var c:=battle.find(uid)
	if c==null or c.base_id!="kame" or c.weapon!="lance" or not c.is_up(): return false
	var model:=AuthoredCombat3D.body(stage.figure(uid))
	if model==null or str(model.player.get_meta("figure_originale",""))!="kame_adulte": return false
	var allies:=battle.side_of(Combatant.ALLY)
	var enemies:=battle.side_of(Combatant.ENEMY)
	return allies.size()==1 and enemies.size()==1 and enemies[0].base_id=="garde_essomba"

static func initial(stage: BattleStage,battle: Battle) -> void:
	if not matches(stage,battle): return
	stage.set_meta("duel_adulte_battle",battle)
	var model:=AuthoredCombat3D.body(stage.figure("kame"))
	model.set_battle_guard(AdultSpearClips3D.prepare(model))
	model.tree.advance(0)

static func guard_usage(d: BattleDirector,uid: String,fallback: String) -> String:
	if not matches(d.stage,d.battle,uid): return fallback
	return AdultSpearClips3D.prepare(AuthoredCombat3D.body(d.stage.figure(uid)))
