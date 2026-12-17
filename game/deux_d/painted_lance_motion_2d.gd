class_name PaintedLanceMotion2D
extends RefCounted
## Les techniques gardent leur identité jusqu'à la peinture ; marqueurs de jeu inchangés.


static func spec(sprite: Sprite3D, usage: String) -> Dictionary:
	if bool(sprite.get_meta("sans_techniques_lance", false)):
		return {}
	if not BattleMotions.is_motion(usage) or SpearReference2D.profile(sprite).is_empty():
		return {}
	if str(sprite.get_meta("figure", "")) != "kame":
		return {}
	return SpearReference2D.data().get("techniques", {}).get(usage.get_slice(":", 1), {})


static func play(sprite: Sprite3D, usage: String, speed: float) -> float:
	var recipe := spec(sprite, usage)
	if recipe.is_empty() or bool(sprite.get_meta("pose_terminale", false)):
		return -1.0
	var marker := CombatPoses2D.impact_of(BattleMotions.legacy(usage))
	CombatPoses2D.cancel(sprite)
	var token := int(sprite.get_meta("geste_peint"))
	sprite.set_meta("frappe_peinte", str(recipe.frappe))
	sprite.set_meta("reprise_peinte_s", float(recipe.tenue_s) + float(recipe.reprise_s))
	CombatPoses2D.show(sprite, str(recipe.depart), token)
	CombatPoses2D._later(sprite.get_tree(), marker * float(recipe.preparation) / speed,
		sprite, str(recipe.elan), token)
	CombatPoses2D._later(sprite.get_tree(), maxf(0.0, marker - CombatPoses2D.LEAD) / speed,
		sprite, str(recipe.frappe), token)
	CombatPoses2D._later(sprite.get_tree(), (marker + float(recipe.tenue_s)) / speed,
		sprite, str(recipe.rearme), token)
	CombatPoses2D._later(sprite.get_tree(),
		(marker + float(recipe.tenue_s) + float(recipe.reprise_s)) / speed,
		sprite, "garde", token)
	return marker
