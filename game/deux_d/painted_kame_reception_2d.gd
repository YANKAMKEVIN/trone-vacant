class_name PaintedKameReception2D
extends RefCounted
## Réception peinte à la lance : absorber sur les jambes, reprendre puis retrouver la garde.

static func applies(body: Sprite3D) -> bool:
	return body != null and str(body.get_meta("figure", "")) == "kame" \
		and not SpearReference2D.profile(body).is_empty() \
		and not bool(body.get_meta("sans_reception_kame", false))


static func play(body: Sprite3D, speed: float) -> bool:
	if not applies(body) or bool(body.get_meta("pose_terminale", false)):
		return false
	var recipe: Dictionary = SpearReference2D.data().get("reception_kame", {})
	if recipe.is_empty():
		return false
	CombatPoses2D.show(body, str(recipe.absorption))
	var token := int(body.get_meta("geste_peint"))
	body.set_meta("reception_kame_token", token)
	body.set_meta("reception_kame_active", true)
	# Une minuterie absorbe déjà le delta de sa création : réserver l'image suivante à ×2.
	var hold := maxf(float(recipe.tenue_s) / speed, 2.0 * body.get_process_delta_time() + 0.001)
	CombatPoses2D._later(body.get_tree(), hold, body, str(recipe.reprise), token)
	CombatPoses2D._later(body.get_tree(), hold + float(recipe.reprise_s) / speed,
		body, str(recipe.rassemble), token)
	var id := body.get_instance_id()
	body.get_tree().create_timer(hold + (float(recipe.reprise_s) + float(recipe.rassemble_s)) / speed).timeout.connect(func() -> void:
		var alive := instance_from_id(id) as Sprite3D
		if alive != null and int(alive.get_meta("geste_peint", 0)) == token:
			alive.set_meta("reception_kame_active", false)
			CombatPoses2D.show(alive, "garde", token))
	return true


static func freeze_fall(body: Sprite3D) -> bool:
	if body == null or not bool(body.get_meta("reception_kame_active", false)) \
		or int(body.get_meta("reception_kame_token", -1)) != int(body.get_meta("geste_peint", 0)):
		return false
	CombatPoses2D.cancel(body)
	body.set_meta("reception_kame_active", false)
	body.set_meta("pose_terminale", true)
	CombatPoses2D.show(body, str(SpearReference2D.data().reception_kame.absorption),
		int(body.get_meta("geste_peint")))
	return true
