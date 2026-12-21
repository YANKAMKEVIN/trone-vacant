class_name BattleGaze
extends Node
## Regards du combat 3D (point 13) : la tête et le cou de chaque combattant humain suivent
## celui que [BattleGazeRules] lui désigne, à chaque image (le corps visé se déplace).
## Le correcteur est un [DialoguePose] propre au combat (« RegardCombat »), posé avant les
## correcteurs des duels écrits : un geste écrit garde toujours le dernier mot sur la tête.
## Réglages [D] : `data/battle/presentation.json` → « regards ».

const NODE_NAME: String = "RegardCombat"

var stage: BattleStage
var battle: Battle
## uid → uid regardé ("" : regard du clip).
var looks: Dictionary = {}
var _poses: Dictionary = {}
var _aim: float = 0.9


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("regards", {})


## Pose les correcteurs sous les corps humains ; null en 2D ou si les regards sont coupés.
static func create(stage_: BattleStage, battle_: Battle) -> BattleGaze:
	if stage_ is BattleStage2D or not bool(settings().get("actif", true)):
		return null
	var gaze := BattleGaze.new()
	gaze.name = "Regards"
	gaze.stage = stage_
	gaze.battle = battle_
	var data := settings()
	for c in battle_.fighters:
		var figure := stage_.figure(c.uid)
		var skeleton := BattleEquipment.skeleton_of(figure) if figure != null else null
		var pose := DialoguePose.attach(skeleton, figure, NODE_NAME)
		if pose == null:
			continue
		pose.look_limits = Vector2(float(data.get("tourne_max_deg", 45.0)),
			float(data.get("penche_max_deg", 15.0)))
		pose.look_rate = float(data.get("vitesse", 4.0))
		gaze._poses[c.uid] = pose
	gaze._aim = float(data.get("hauteur_visee", 0.9))
	stage_.add_child(gaze)
	gaze.idle()
	return gaze


func pose_of(uid: String) -> DialoguePose:
	return _poses.get(uid) as DialoguePose


## Au début d'une action de [param actor] sur [param targets].
func focus(actor: String, targets: Array[String]) -> void:
	looks = BattleGazeRules.during_action(_entries(), actor, targets,
		bool(settings().get("acteur_regarde_cible", false)))
	_apply()


## Entre deux actions : chacun surveille la menace la plus proche.
func idle() -> void:
	var spots := {}
	for c in battle.fighters:
		if stage.figure(c.uid) != null:
			spots[c.uid] = stage.home_of(c.uid).origin
	looks = BattleGazeRules.idle(_entries(), spots)
	_apply()


func _entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c in battle.fighters:
		var figure := stage.figure(c.uid)
		out.append({"uid": c.uid, "ally": c.is_ally(),
			"up": c.is_fighting() and figure != null and figure.visible})
	return out


func _process(_delta: float) -> void:
	_apply()


func _apply() -> void:
	for uid: String in _poses:
		var pose: DialoguePose = _poses[uid]
		if not is_instance_valid(pose):
			continue
		var other := String(looks.get(uid, ""))
		var figure := stage.figure(other) if not other.is_empty() else null
		var me := battle.find(uid)
		var them := battle.find(other) if figure != null else null
		if figure == null or not figure.visible or me == null or not me.is_fighting() \
				or them == null or not them.is_fighting():
			pose.look_at_point(Vector3.INF)
			continue
		pose.look_at_point(figure.global_position + Vector3.UP * float(figure.get_meta("taille", 1.6)) * _aim)
