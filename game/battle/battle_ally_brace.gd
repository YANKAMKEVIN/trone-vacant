class_name BattleAllyBrace
extends RefCounted
## Point 48 : les alliés hors tour restent présents. Quand un allié encaisse un coup qui fait
## mal, ses voisins (à moins de « rayon » m) resserrent leur garde : un petit pas en arrière
## (« recul » m, loin de l'attaquant) un instant après l'impact, puis ils reviennent à leur
## place. Le regard ([BattleGaze]) fait déjà tourner les têtes ; ici, c'est le corps qui
## répond. Ni en 2D, ni en mouvement réduit, ni pour les objets plantés ou les corps à terre.
## Réglages [D] : `presentation.json` → « allies_presents ».


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("allies_presents", {})


## Voisins qui resserrent leur garde quand [param hit_uid] est touché.
static func neighbours(stage: BattleStage, battle: Battle, hit_uid: String) -> Array[String]:
	var out: Array[String] = []
	var hit := battle.find(hit_uid)
	var f := stage.figure(hit_uid)
	if hit == null or f == null or not hit.is_ally():
		return out
	var radius := float(settings().get("rayon", 3.5))
	for c: Combatant in battle.fighters:
		if c.uid == hit_uid or not c.is_ally() or not c.is_fighting():
			continue
		var other := stage.figure(c.uid)
		if other != null and other.visible and not stage.rooted(c.uid) \
				and other.global_position.distance_to(f.global_position) <= radius:
			out.append(c.uid)
	return out


## Fait resserrer la garde des voisins de [param hit_uid] ; rend leurs uid.
static func play(stage: BattleStage, battle: Battle, hit_uid: String, source_uid: String) -> Array[String]:
	var spec := settings()
	if stage is BattleStage2D or stage.reduced_motion or not bool(spec.get("actif", true)):
		return [] as Array[String]
	var who := neighbours(stage, battle, hit_uid)
	var source := stage.figure(source_uid)
	var speed := maxf(stage.speed, 0.01)
	for uid in who:
		var f := stage.figure(uid)
		var home := stage.home_of(uid).origin
		var away := home - (source.global_position if source != null else stage.figure(hit_uid).global_position)
		away.y = 0.0
		if away.length() < 0.01:
			continue
		var target := home + away.normalized() * float(spec.get("recul", 0.07))
		var tw := f.create_tween()
		tw.tween_interval(float(spec.get("delai", 0.06)) / speed)
		tw.tween_property(f, "position", target, float(spec.get("aller", 0.12)) / speed) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(f, "position", home, float(spec.get("retour", 0.28)) / speed) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return who
