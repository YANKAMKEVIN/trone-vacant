class_name PaintedGuardReaction2D
extends RefCounted
## Une intention de contact consommable, puis une réaction peinte propre à la technique.

static func prepare(stage: BattleStage2D, actor: String, targets: Array[String], technique: String) -> void:
	var source := SpearDuel2D.sprite(stage, actor)
	if source == null or str(source.get_meta("figure", "")) != "kame":
		return
	for uid in targets:
		var body := SpearDuel2D.sprite(stage, uid)
		if body == null:
			continue
		# Écraser aussi par une technique inconnue : jamais réutiliser le coup précédent.
		body.set_meta("impact_garde_en_attente", {"source": actor, "technique": technique,
			"token": int(body.get_meta("geste_peint", 0))})

static func play(body: Sprite3D, source: String, speed: float) -> bool:
	if body == null:
		return false
	var context: Dictionary = body.get_meta("impact_garde_en_attente", {})
	if body.has_meta("impact_garde_en_attente"):
		body.remove_meta("impact_garde_en_attente")
	if context.is_empty() or str(context.source) != source \
			or int(context.token) != int(body.get_meta("geste_peint", 0)):
		return false
	if str(body.get_meta("figure", "")) != "garde_essomba" \
			or SpearReference2D.profile(body).is_empty() \
			or bool(body.get_meta("sans_reactions_garde", false)):
		return false
	var spec: Dictionary = SpearReference2D.data().get("reactions_garde", {}).get(str(context.technique), {})
	if spec.is_empty() or bool(body.get_meta("pose_terminale", false)):
		return false
	CombatPoses2D.show(body, str(spec.pose))
	var token := int(body.get_meta("geste_peint"))
	body.set_meta("reaction_garde_token", token)
	body.set_meta("reaction_garde_pose", str(spec.pose))
	body.set_meta("reaction_garde_active", true)
	var hold := maxf(float(spec.tenue_s) / speed, 2.0 * body.get_process_delta_time() + 0.001)
	var recovery := "parade" if bool(body.get_meta("sans_reprises_garde", false)) else str(spec.get("retour", "parade"))
	CombatPoses2D._later(body.get_tree(), hold, body, recovery, token)
	var id := body.get_instance_id()
	body.get_tree().create_timer(hold + float(spec.reprise_s) / speed, false).timeout.connect(func() -> void:
		var alive := instance_from_id(id) as Sprite3D
		if alive != null and int(alive.get_meta("geste_peint", 0)) == token:
			alive.set_meta("reaction_garde_active", false)
			CombatPoses2D.show(alive, "garde", token))
	return true

## La mort garde la réaction du coup fatal ; les minuteries ne peuvent plus relever le garde.
static func freeze_fall(body: Sprite3D) -> bool:
	if not bool(body.get_meta("reaction_garde_active", false)) \
			or int(body.get_meta("reaction_garde_token", -1)) != int(body.get_meta("geste_peint", 0)):
		return false
	CombatPoses2D.cancel(body)
	body.set_meta("pose_terminale", true)
	body.set_meta("reaction_garde_active", false)
	CombatPoses2D.show(body, str(body.get_meta("reaction_garde_pose")), int(body.get_meta("geste_peint")))
	return true
