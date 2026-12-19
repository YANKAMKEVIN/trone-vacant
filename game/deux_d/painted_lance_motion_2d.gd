class_name PaintedLanceMotion2D
extends RefCounted
## Les techniques gardent leur identité ; un même marqueur peint annonce et joue le contact.


static func spec(sprite: Sprite3D, usage: String) -> Dictionary:
	if bool(sprite.get_meta("sans_techniques_lance", false)):
		return {}
	if not BattleMotions.is_motion(usage) or SpearReference2D.profile(sprite).is_empty():
		return {}
	var who := str(sprite.get_meta("figure", ""))
	var section := "techniques" if who == "kame" else "attaques_garde" if who == "garde_essomba" else "attaques_conduit" if who == "porte_conduit" else ""
	if section.is_empty() or bool(sprite.get_meta("sans_attaques_garde", false)):
		return {}
	return SpearReference2D.data().get(section, {}).get(usage.get_slice(":", 1), {})


static func play(sprite: Sprite3D, usage: String, speed: float) -> float:
	var recipe := spec(sprite, usage)
	if recipe.is_empty() or bool(sprite.get_meta("pose_terminale", false)):
		return -1.0
	var marker := impact(sprite, usage)
	CombatPoses2D.cancel(sprite)
	var token := int(sprite.get_meta("geste_peint"))
	sprite.set_meta("sequence_lance_peinte", recipe)
	sprite.set_meta("sequence_lance_token", token)
	sprite.set_meta("contact_lance_token", -1)
	sprite.set_meta("frappe_peinte", str(recipe.frappe))
	sprite.set_meta("reprise_peinte_s", float(recipe.tenue_s) + float(recipe.reprise_s))
	CombatPoses2D.show(sprite, str(recipe.depart), token)
	CombatPoses2D._later(sprite.get_tree(), marker * float(recipe.preparation) / speed,
		sprite, str(recipe.elan), token)
	if _intermediates(sprite) and recipe.has("transition_aller"):
		var step: Dictionary = recipe.transition_aller
		CombatPoses2D._later(sprite.get_tree(), maxf(0.0, marker - float(step.avance_s)) / speed,
			sprite, str(step.pose), token)
	CombatPoses2D._later(sprite.get_tree(), maxf(0.0, marker - CombatPoses2D.LEAD) / speed,
		sprite, str(recipe.frappe), token)
	return marker


## La cadence du rendu et l'attente de contact peuvent dépasser le marqueur nominal.
## Ne jamais réarmer avant le vrai événement ; tenir la silhouette après ce contact.
static func contact(sprite: Sprite3D, speed: float) -> void:
	if sprite == null:
		return
	var token := int(sprite.get_meta("sequence_lance_token", -1))
	if token < 0 or token != int(sprite.get_meta("geste_peint", 0)) \
			or token == int(sprite.get_meta("contact_lance_token", -1)):
		return
	var recipe: Dictionary = sprite.get_meta("sequence_lance_peinte", {})
	if recipe.is_empty():
		return
	sprite.set_meta("contact_lance_token", token)
	# Une nouvelle minuterie compte déjà le delta de son image de création.
	# Réserver aussi l'image suivante avant de passer au réarmement (notamment à ×2/30 Hz).
	var hold := maxf(float(recipe.tenue_s) / speed, 2.0 * sprite.get_process_delta_time() + 0.001)
	var recovery := float(recipe.reprise_s) / speed
	sprite.set_meta("reprise_peinte_s", (hold + recovery) * speed)
	CombatPoses2D.show(sprite, str(recipe.frappe), token)
	if _intermediates(sprite) and recipe.has("transition_retour"):
		var step: Dictionary = recipe.transition_retour
		CombatPoses2D._later(sprite.get_tree(), hold, sprite, str(step.pose), token)
		CombatPoses2D._later(sprite.get_tree(), hold + recovery * float(step.part),
			sprite, str(recipe.rearme), token)
	else:
		CombatPoses2D._later(sprite.get_tree(), hold, sprite, str(recipe.rearme), token)
	CombatPoses2D._later(sprite.get_tree(),
		hold + recovery,
		sprite, "garde", token)


static func _intermediates(sprite: Sprite3D) -> bool:
	return not bool(sprite.get_meta("sans_intermediaires_lance", false))


## La prédiction et le geste utilisent exactement le même marqueur peint.
static func impact(sprite: Sprite3D, usage: String) -> float:
	var recipe := spec(sprite, usage)
	return float(recipe.get("impact_s", CombatPoses2D.impact_of(BattleMotions.legacy(usage))))


## Une préparation dessinée annonce le garde sans faire glisser son pied porteur.
static func tell(stage: BattleStage, uid: String, technique: String) -> bool:
	if not stage is BattleStage2D:
		return false
	var body := SpearDuel2D.sprite(stage, uid)
	if body == null or not str(body.get_meta("figure", "")) in ["garde_essomba", "porte_conduit"]:
		return false
	var recipe := spec(body, BattleMotions.usage(technique, "lance", "melee"))
	if recipe.is_empty() or bool(body.get_meta("pose_terminale", false)):
		return false
	CombatPoses2D.show(body, str(recipe.elan))
	return true
