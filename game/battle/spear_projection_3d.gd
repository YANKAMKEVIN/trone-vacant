class_name SpearProjection3D
extends RefCounted
## Pilote adulte à distance : geste tenu à deux mains, émission au vrai fer.
const PATH := "res://data/battle/projection_lance_3d.json"

const TRAVEL := ["trait_ancestral", "arc_ancestral", "front_royal"]
const PROFILES := {"trait_du_pere": PATH, "cercle_de_lance": "res://data/battle/cercle_lance_3d.json",
	"garde_lointaine": "res://data/battle/garde_lointaine_3d.json"}

static func data(id: String = "trait_du_pere") -> Dictionary:
	return DataFile.load_dict(PROFILES[id]) if PROFILES.has(id) else {}

static func applies(d: BattleDirector, uid: String, id: String) -> bool:
	return PROFILES.has(id) and AdultSpearDuel3D.adult_spear(d.stage, d.battle, uid)

static func plan(d: BattleDirector, uid: String, id: String, original: Dictionary) -> Dictionary:
	if not applies(d, uid, id): return original
	var out := original.duplicate(true)
	out.merge(data(id).plan, true)
	return out

static func marker(id: String = "trait_du_pere") -> float:
	return float(data(id).geste.contact_s)

static func warm(d: BattleDirector, uid: String, id: String) -> void:
	if applies(d, uid, id):
		AdultSpearClips3D.prepare(AuthoredCombat3D.body(d.stage.figure(uid)), id, data(id).geste)

static func play(d: BattleDirector, uid: String) -> float:
	var figure := d.stage.figure(uid)
	var model := AuthoredCombat3D.body(figure)
	var id := d._motion_id if PROFILES.has(d._motion_id) else "trait_du_pere"
	var clip := AdultSpearClips3D.prepare(model, id, data(id).geste)
	var feet := BattleFootwork.of(figure)
	if feet != null: feet.begin(Vector3.ZERO, d._height(uid), true)
	var clock := AdultSpearClock3D.start(figure, model, clip, d.speed)
	SpearProjectionCharge3D.start(d, uid, clock)
	return marker(id)

static func tip(d: BattleDirector, uid: String) -> Vector3:
	var figure := d.stage.figure(uid)
	var spear := figure.find_child("Arme_lance", true, false) as MeshInstance3D
	if spear == null: return d._chest(uid)
	var skeleton := BattleEquipment.skeleton_of(figure)
	if skeleton != null: skeleton.force_update_all_bone_transforms()
	return d.stage.to_local(spear.to_global(Vector3(0, spear.get_aabb().end.y, 0)))

static func contact(d: BattleDirector, uid: String, target: String) -> bool:
	if not applies(d, uid, d._motion_id): return false
	FxSpearImpact.emit(d.fx, d._chest(target), tip(d, uid), data(d._motion_id).choc)
	return true

static func focus(d: BattleDirector, uid: String, targets: Array[String], fallback: Vector3) -> Vector3:
	if not applies(d, uid, d._motion_id) or not bool(data(d._motion_id).get("groupe", false)):
		return fallback
	var center := Vector3.ZERO
	for target in targets: center += d._feet(target)
	return d._feet(uid).lerp(center / targets.size(), .45) if not targets.is_empty() else fallback

static func travel(fx: BattleFx, kind: String, from: Vector3, to: Vector3, color: Color, seconds: float) -> void:
	var duration := BattleFx.travel_duration(kind, seconds)
	if kind == "front_royal": await FxSpearFront.emit(fx, from, to, duration)
	elif kind == "arc_ancestral": await FxSpearArc.emit(fx, from, to, color, duration)
	else: await FxSpearProjection.emit(fx, from, to, color, duration)
