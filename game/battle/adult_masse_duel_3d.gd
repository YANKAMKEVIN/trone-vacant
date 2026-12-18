class_name AdultMasseDuel3D
extends RefCounted
## Poids, écrasement et pendule : trois gestes adultes, coûts/effets canoniques conservés.
const PATH := "res://data/battle/duel_masse_3d.json"
const IDS := ["frapper_masse", "fracas", "coup_de_tambour"]

static func data() -> Dictionary:
	return DataFile.load_dict(PATH)

static func matches(stage: BattleStage, battle: Battle, uid: String = "kame") -> bool:
	if stage is BattleStage2D or stage.rooted(uid): return false
	var actor := battle.find(uid)
	if actor == null or actor.base_id != "kame" or actor.weapon != "masse" or not actor.is_up(): return false
	var model := AuthoredCombat3D.body(stage.figure(uid))
	var foes := battle.side_of(Combatant.ENEMY)
	return model != null and str(model.player.get_meta("figure_originale", "")) == "kame_adulte" \
		and battle.side_of(Combatant.ALLY).size() == 1 and foes.size() == 1 and foes[0].base_id == "garde_essomba"

static func applies(d: BattleDirector, uid: String) -> bool:
	return d._motion_id in IDS and matches(d.stage, d.battle, uid)

static func equipment(figure: Node3D) -> void:
	var mesh := figure.find_child("Arme_masse", true, false) as MeshInstance3D
	if mesh != null: mesh.position = AdultSpearClips3D.vector(data().prise_position)

static func guard(model: KameModel) -> String:
	return AdultSpearClips3D.prepare(model, "masse_garde", data().garde)

static func initial(stage: BattleStage, battle: Battle) -> void:
	if not matches(stage, battle): return
	stage.set_meta("duel_adulte_battle", battle)
	var figure := stage.figure("kame")
	equipment(figure)
	var model := AuthoredCombat3D.body(figure)
	model.set_battle_guard(guard(model))
	for id in IDS: prepare(model, id)
	model.tree.advance(0)

static func guard_usage(d: BattleDirector, uid: String, fallback: String) -> String:
	if not matches(d.stage, d.battle, uid): return fallback
	equipment(d.stage.figure(uid))
	return guard(AuthoredCombat3D.body(d.stage.figure(uid)))

static func prepare(model: KameModel, id: String) -> String:
	return AdultSpearClips3D.prepare(model, "masse_" + id, data()[id])

static func marker(id: String) -> float:
	return float(data()[id].contact_s)

static func play(d: BattleDirector, uid: String) -> float:
	var figure := d.stage.figure(uid)
	equipment(figure)
	var model := AuthoredCombat3D.body(figure)
	var clip := prepare(model, d._motion_id)
	var feet := BattleFootwork.of(figure)
	if feet != null: feet.begin(Vector3.ZERO, d._height(uid), true)
	AdultSpearClock3D.start(figure, model, clip, d.speed)
	return marker(d._motion_id)

static func contact(d: BattleDirector, uid: String) -> float:
	var at := play(d, uid)
	var timer := d.stage.figure(uid).create_tween()
	timer.tween_interval(at / d.speed)
	d._contacts[uid] = timer
	return at

static func head_local() -> Vector3:
	return Vector3(0, float(ArmamentMesh.data().armes.masse.longueur) * .65, 0)

static func head_at(figure: Node3D, id: String) -> Vector3:
	var model := AuthoredCombat3D.body(figure)
	var clip := model.player.get_animation(prepare(model, id))
	var poses := CombatArmPose.sample(clip, model.skeleton, marker(id))
	var hand := DialoguePose.bone_of(model.skeleton, "RightHand")
	var mesh := figure.find_child("Arme_masse", true, false) as MeshInstance3D
	return figure.to_local(model.skeleton.to_global(poses[hand] * mesh.transform * head_local()))

static func reach(figure: Node3D, id: String) -> float:
	return maxf(.4, -head_at(figure, id).z)

static func plan(d: BattleDirector, uid: String, id: String, original: Dictionary) -> Dictionary:
	if not id in IDS or not matches(d.stage, d.battle, uid): return original
	var out := original.duplicate(true)
	out.merge(data()[id].plan, true)
	return out


static func contact_fx(d: BattleDirector,plan_: Dictionary,uid: String,target: String) -> bool:
	if not applies(d,uid): return false
	var figure:=d.stage.figure(uid)
	var model:=AuthoredCombat3D.body(figure)
	model.skeleton.force_update_all_bone_transforms()
	var mesh:=figure.find_child("Arme_masse",true,false) as MeshInstance3D
	var at:=d.stage.to_local(mesh.to_global(head_local()))
	var height:=d._height(target)
	# Passer par spawn conserve le banc sans particules et les autres substitutions de FX.
	d.fx.spawn(str(data()[d._motion_id].plan.impact[0]),at-Vector3.UP*height*.6,
		Color(str(plan_.couleur)),height,d._chest(uid),float(plan_.lumiere))
	return true
