class_name AdultSpearDuel3D
extends RefCounted
## Garde adulte/lance réutilisable ; contacts et défense chorégraphiés restent limités au duel humain.

static func adult_spear(stage: BattleStage,battle: Battle,uid: String="kame") -> bool:
	if stage is BattleStage2D: return false
	var c:=battle.find(uid)
	if c==null or c.base_id!="kame" or c.weapon!="lance" or not c.is_up(): return false
	var model:=AuthoredCombat3D.body(stage.figure(uid))
	return model!=null and str(model.player.get_meta("figure_originale",""))=="kame_adulte"

static func matches(stage: BattleStage,battle: Battle,uid: String="kame") -> bool:
	if not adult_spear(stage,battle,uid) or stage.rooted(uid): return false
	var allies:=battle.side_of(Combatant.ALLY)
	var enemies:=battle.side_of(Combatant.ENEMY)
	return allies.size()==1 and enemies.size()==1 and enemies[0].base_id=="garde_essomba"

static func initial(stage: BattleStage,battle: Battle) -> void:
	if not adult_spear(stage,battle): return
	stage.set_meta("duel_adulte_battle",battle)
	var model:=AuthoredCombat3D.body(stage.figure("kame"))
	if matches(stage,battle):
		for id in ["frapper_lance","percee","balayage"]:
			AdultSpearAttacks3D.prepare(model,id)
		AdultSpearDefense3D.prepare(model)
	model.set_battle_guard(AdultSpearClips3D.prepare(model))
	model.tree.advance(0)

static func guard_usage(d: BattleDirector,uid: String,fallback: String) -> String:
	if not adult_spear(d.stage,d.battle,uid): return fallback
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

static func defense_frame(stage: BattleStage,battle: Battle,uid: String) -> Transform3D:
	if not matches(stage,battle,uid): return stage.turn_frame(uid,battle)
	var figure:=stage.figure(uid)
	var model:=AuthoredCombat3D.body(figure)
	var settings:=AuthoredDuel3D.framing(stage,battle,stage.camera_spec()).duplicate(true)
	settings.merge(settings.tour,true)
	settings.champ=stage.camera.fov*minf(1,float(BattleDefense.partitions().focale.champ))
	settings.cadre.bas=float(AdultSpearClips3D.data().camera_defense.bas_corps)
	# Le cadrage par racine oubliait le pied arrière de la fente et le pas d'esquive.
	var bounds: Array=[]
	var pose:=CombatArmPose.sample(model.player.get_animation(AdultSpearClips3D.prepare(model)),model.skeleton,0)
	var profiles:=DataFile.load_dict(AdultSpearDefense3D.PATH)
	for part in ["LeftFoot","RightFoot","Head"]:
		var point:=stage.to_local(model.skeleton.to_global(pose[DialoguePose.bone_of(model.skeleton,part)].origin))
		bounds.append(BattleFraming.body(point,0))
		for kind in ["esquive","parade","encaisser"]:
			bounds.append(BattleFraming.body(point+figure.basis*AdultSpearClips3D.vector(profiles[kind].deplacement),0))
	var enemy:=battle.side_of(Combatant.ENEMY)[0].uid
	var frame:=BattleFraming.fit(stage._body(uid),bounds,[stage._body(enemy)],settings,stage.aspect())
	return stage.clear_of_walls(frame,figure.position+Vector3.UP*.9)

static func defense_anchor(stage: BattleStage,uid: String) -> Vector2:
	var model:=AuthoredCombat3D.body(stage.figure(uid))
	if model==null: return stage.head_on_screen(uid,.2)
	var head:=DialoguePose.bone_of(model.skeleton,"Head")
	if head<0: return stage.head_on_screen(uid,.2)
	var point:=model.skeleton.to_global(model.skeleton.get_bone_global_pose(head).origin)
	point+=Vector3.UP*float(AdultSpearClips3D.data().camera_defense.cercle_levee_m)
	return stage.camera.unproject_position(point)

static func hold_defense_camera(d: BattleDirector,actor: String) -> bool:
	if d.partition==null or d.battle.find(actor).is_ally() or not matches(d.stage,d.battle): return false
	var figure:=d.stage.figure("kame")
	if figure.get_node_or_null("DefenseAdulte")!=null: return true
	var clock:=figure.get_node_or_null("GesteAdulte") as AdultSpearClock3D
	return clock!=null and not clock.done and clock.clip.get_slice("/",1) in ["esquive","parade","encaisser"]

static func settle_defense_camera(d: BattleDirector,actor: String) -> void:
	while hold_defense_camera(d,actor): await d.stage.get_tree().process_frame
