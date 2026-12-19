class_name AdultSabreDuel3D
extends RefCounted
## Deux coupes à une main : garde propre, liaison depuis la pose réellement jouée.
const PATH := "res://data/battle/duel_sabre_3d.json"

static func data() -> Dictionary:
	return DataFile.load_dict(PATH)

static func matches(stage: BattleStage, battle: Battle, uid: String = "kame") -> bool:
	if stage is BattleStage2D or stage.rooted(uid): return false
	var actor := battle.find(uid)
	if actor == null or actor.base_id != "kame" or actor.weapon != "sabre" or not actor.is_up(): return false
	var model := AuthoredCombat3D.body(stage.figure(uid))
	var foes := battle.side_of(Combatant.ENEMY)
	return model != null and str(model.player.get_meta("figure_originale", "")) == "kame_adulte" \
		and battle.side_of(Combatant.ALLY).size() == 1 and foes.size() == 1 and foes[0].base_id == "garde_essomba"

static func applies(d: BattleDirector, uid: String) -> bool:
	return d._motion_id == "frapper_sabre" and matches(d.stage, d.battle, uid)

static func guard(model: KameModel) -> String:
	return AdultSpearClips3D.prepare(model, "sabre_garde", data().garde)

static func initial(stage: BattleStage, battle: Battle) -> void:
	if not matches(stage, battle): return
	var model := AuthoredCombat3D.body(stage.figure("kame"))
	model.set_battle_guard(guard(model))
	for beat in 2: prepare(model, beat)
	model.tree.advance(0)

static func guard_usage(d: BattleDirector, uid: String, fallback: String) -> String:
	return guard(AuthoredCombat3D.body(d.stage.figure(uid))) if matches(d.stage, d.battle, uid) else fallback

static func prepare(model: KameModel, beat: int) -> String:
	return AdultSpearClips3D.prepare(model, "sabre_coupe%d" % mini(beat, 1), data().coupes[mini(beat, 1)])

static func marker(beat: int) -> float:
	return float(data().coupes[mini(beat, 1)].contact_s)

static func play(d: BattleDirector, uid: String) -> float:
	var figure := d.stage.figure(uid)
	var model := AuthoredCombat3D.body(figure)
	var clip := prepare(model, d._motion_beat)
	var previous := figure.get_node_or_null("GesteAdulte") as AdultSpearClock3D
	if d._motion_beat > 0 and previous != null and not previous.done:
		clip = bridge(model, clip, previous.clip, previous.elapsed)
	var feet := BattleFootwork.of(figure)
	if feet != null: feet.begin(Vector3.ZERO, d._height(uid), true)
	AdultSpearClock3D.start(figure, model, clip, d.speed)
	return marker(d._motion_beat)

static func contact(d: BattleDirector, uid: String) -> float:
	var at := play(d, uid)
	var timer := d.stage.figure(uid).create_tween()
	timer.tween_interval(at / d.speed)
	d._contacts[uid] = timer
	return at

## Une entrée tardive ne doit pas recoller la seconde coupe à une pose arbitraire.
static func bridge(model: KameModel, next: String, old: String, elapsed: float) -> String:
	var source := model.player.get_animation(old)
	var clip := model.player.get_animation(next).duplicate(true) as Animation
	var duration := float(data().liaison_s)
	for track in clip.get_track_count():
		if source.track_get_path(track) != clip.track_get_path(track): continue
		var kind := clip.track_get_type(track)
		var value: Variant
		if kind == Animation.TYPE_ROTATION_3D: value = source.rotation_track_interpolate(track, elapsed)
		elif kind == Animation.TYPE_POSITION_3D: value = source.position_track_interpolate(track, elapsed)
		else: continue
		while clip.track_get_key_count(track) > 0 and clip.track_get_key_time(track, 0) < duration:
			clip.track_remove_key(track, 0)
		clip.track_insert_key(track, 0, value)
	var library := model.player.get_animation_library(AdultSpearClips3D.LIBRARY)
	if library.has_animation("sabre_liaison"): library.remove_animation("sabre_liaison")
	library.add_animation("sabre_liaison", clip)
	model.tree.clear_caches()
	return AdultSpearClips3D.LIBRARY + "/sabre_liaison"

static func reach(figure: Node3D) -> float:
	var model := AuthoredCombat3D.body(figure)
	var clip := model.player.get_animation(prepare(model, 0))
	var poses := CombatArmPose.sample(clip, model.skeleton, marker(0))
	var hand := DialoguePose.bone_of(model.skeleton, "RightHand")
	var sword := figure.find_child("Arme_sabre", true, false) as MeshInstance3D
	var point := poses[hand] * sword.transform * Vector3(0, sword.get_aabb().end.y * .6, 0)
	return maxf(.4, -figure.to_local(model.skeleton.to_global(point)).z)
