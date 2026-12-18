class_name SpearProjection3D
extends RefCounted
## Pilote adulte à distance : geste tenu à deux mains, émission au vrai fer.
const PATH := "res://data/battle/projection_lance_3d.json"

static func data() -> Dictionary:
	return DataFile.load_dict(PATH)

static func applies(d: BattleDirector, uid: String, id: String) -> bool:
	if d.stage is BattleStage2D or id != String(data().technique): return false
	var actor := d.battle.find(uid)
	if actor == null or actor.base_id != "kame" or actor.weapon != "lance" or not actor.is_up(): return false
	var model := AuthoredCombat3D.body(d.stage.figure(uid))
	return model != null and str(model.player.get_meta("figure_originale", "")) == "kame_adulte"

static func plan(d: BattleDirector, uid: String, id: String, original: Dictionary) -> Dictionary:
	if not applies(d, uid, id): return original
	var out := original.duplicate(true)
	out.merge(data().plan, true)
	return out

static func marker() -> float:
	return float(data().geste.contact_s)

static func warm(d: BattleDirector, uid: String, id: String) -> void:
	if applies(d, uid, id):
		AdultSpearClips3D.prepare(AuthoredCombat3D.body(d.stage.figure(uid)), "trait_du_pere", data().geste)

static func play(d: BattleDirector, uid: String) -> float:
	var figure := d.stage.figure(uid)
	var model := AuthoredCombat3D.body(figure)
	var clip := AdultSpearClips3D.prepare(model, "trait_du_pere", data().geste)
	var feet := BattleFootwork.of(figure)
	if feet != null: feet.begin(Vector3.ZERO, d._height(uid), true)
	var clock := AdultSpearClock3D.start(figure, model, clip, d.speed)
	SpearProjectionCharge3D.start(d, uid, clock)
	return marker()

static func tip(d: BattleDirector, uid: String) -> Vector3:
	var figure := d.stage.figure(uid)
	var spear := figure.find_child("Arme_lance", true, false) as MeshInstance3D
	if spear == null: return d._chest(uid)
	var skeleton := BattleEquipment.skeleton_of(figure)
	if skeleton != null: skeleton.force_update_all_bone_transforms()
	return d.stage.to_local(spear.to_global(Vector3(0, spear.get_aabb().end.y, 0)))

static func contact(d: BattleDirector, uid: String, target: String) -> bool:
	if not applies(d, uid, d._motion_id): return false
	FxSpearImpact.emit(d.fx, d._chest(target), tip(d, uid))
	return true
