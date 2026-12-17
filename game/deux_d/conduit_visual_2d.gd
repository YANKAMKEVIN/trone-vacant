class_name ConduitVisual2D
extends RefCounted
## Le corps garde sa réserve chargée entre les tours, comme l'intention annoncée.


static func sync(stage: BattleStage, battle: Battle) -> void:
	if not stage is BattleStage2D or battle.tactics.conduit.spec.is_empty():
		return
	var cycle := battle.tactics.conduit
	var body := SpearDuel2D.sprite(stage, String(cycle.spec.id))
	if body == null:
		return
	var idle := "garde"
	if cycle.phase == "charge":
		idle = str(SpearReference2D.data().attaques_conduit[String(cycle.spec.preparation)].frappe)
	body.set_meta("repos_peint", idle)
	var pose := str(body.get_meta("pose_peinte", ""))
	if pose in ["garde", "charge"] and not bool(body.get_meta("pose_terminale", false)):
		CombatPoses2D.show(body, idle)
