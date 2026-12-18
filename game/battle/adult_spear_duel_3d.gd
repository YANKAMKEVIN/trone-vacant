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
	for id in ["frapper_lance","percee","balayage"]:
		AdultSpearAttacks3D.prepare(model,id)
	AdultSpearDefense3D.prepare(model)
	model.set_battle_guard(AdultSpearClips3D.prepare(model))
	model.tree.advance(0)

static func guard_usage(d: BattleDirector,uid: String,fallback: String) -> String:
	if not matches(d.stage,d.battle,uid): return fallback
	return AdultSpearClips3D.prepare(AuthoredCombat3D.body(d.stage.figure(uid)))

static func attacks(d: BattleDirector,uid: String,gesture: String) -> bool:
	return gesture in ["melee","estoc","charge_longue"] and matches(d.stage,d.battle,uid) \
		and AdultSpearAttacks3D.supports(d._motion_id)

static func play(d: BattleDirector,uid: String) -> float:
	var figure:=d.stage.figure(uid)
	var model:=AuthoredCombat3D.body(figure)
	var name:=AdultSpearAttacks3D.prepare(model,d._motion_id)
	var feet:=BattleFootwork.of(figure)
	feet.begin(Vector3.ZERO,d._height(uid),true)
	AdultSpearClock3D.start(figure,model,name,d.speed)
	return AdultSpearAttacks3D.marker(d._motion_id)

static func contact(d: BattleDirector,uid: String) -> float:
	var marker:=play(d,uid)
	var timer:=d.stage.figure(uid).create_tween()
	timer.tween_interval(marker/d.speed)
	d._contacts[uid]=timer
	return marker

static func finish(d: BattleDirector,uid: String) -> bool:
	var figure:=d.stage.figure(uid)
	var clock:=figure.get_node_or_null("GesteAdulte") as AdultSpearClock3D if figure!=null else null
	if clock==null: return d.battle.find(uid).is_up()
	if not clock.done: await clock.finished
	if not d.battle.find(uid).is_up(): return false
	var feet:=BattleFootwork.of(figure)
	if feet!=null and feet.active:
		feet.release(d.speed)
		await feet.wait_idle()
	return true
