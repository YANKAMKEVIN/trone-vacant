class_name BattleOpeningGuard
extends RefCounted
## Point 79 : avant le premier tour, chaque combattant se met en garde au lieu d'apparaître
## figé à sa place. Il part d'un pas en retrait (« recul » m, à l'opposé de son camp adverse)
## et avance jusqu'à sa place avec ses vrais appuis ([BattleFootwork]), l'un après l'autre
## (« decalage » s), sur « duree » s. Les objets plantés (poteau, mannequin) ne bougent pas.
## Absent en 2D ; mouvement réduit : rien ne bouge. Réglages [D] : `presentation.json` →
## « mise_en_garde ».


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("mise_en_garde", {})


static func enabled(stage: BattleStage) -> bool:
	return stage != null and not stage is BattleStage2D and not stage.reduced_motion \
		and bool(settings().get("actif", true))


## Uid des combattants qui se mettront en garde, dans l'ordre (alliés puis ennemis).
static func movers(stage: BattleStage, battle: Battle) -> Array[String]:
	var out: Array[String] = []
	for side in [true, false]:
		for c: Combatant in battle.fighters:
			if c.active and c.is_ally() == side and stage.figure(c.uid) != null \
					and stage.figure(c.uid).visible and not stage.rooted(c.uid):
				out.append(c.uid)
	return out


## Joue la mise en garde ; rend la durée réelle (s) jusqu'à ce que tous soient en place.
static func play(stage: BattleStage, battle: Battle) -> float:
	if not enabled(stage):
		return 0.0
	var spec := settings()
	var speed := maxf(stage.speed, 0.01)
	var back := float(spec.get("recul", 0.3))
	var duration := float(spec.get("duree", 0.45)) / speed
	var stagger := float(spec.get("decalage", 0.08)) / speed
	var uids := movers(stage, battle)
	for i in uids.size():
		var uid := uids[i]
		var f := stage.figure(uid)
		var home := stage.home_of(uid).origin
		var facing := _toward_foes(stage, battle, uid, home)
		var start := home - facing * back
		f.position = start
		var feet := BattleFootwork.of(f)
		var tw := f.create_tween()
		tw.tween_interval(stagger * i)
		if feet != null:
			tw.tween_callback(feet.begin.bind(home - start, float(f.get_meta("taille", 1.6))))
			tw.tween_method(BattleMotionTravel._step.bind(f, start, home, 0.0, 0.0), 0.0, 1.0, duration)
		else:
			tw.tween_property(f, "position", home, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			if is_instance_valid(f):
				f.position = home)
	return duration + stagger * maxi(uids.size() - 1, 0) if not uids.is_empty() else 0.0


## Direction (horizontale) vers le centre du camp adverse.
static func _toward_foes(stage: BattleStage, battle: Battle, uid: String, home: Vector3) -> Vector3:
	var ally := battle.find(uid).is_ally()
	var sum := Vector3.ZERO
	var n := 0
	for c: Combatant in battle.fighters:
		if c.active and c.is_ally() != ally and stage.figure(c.uid) != null:
			sum += stage.home_of(c.uid).origin
			n += 1
	var dir := (sum / float(n) - home) if n > 0 else Vector3.ZERO
	dir.y = 0.0
	return dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
