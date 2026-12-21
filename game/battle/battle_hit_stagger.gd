class_name BattleHitStagger
extends RefCounted
## Point 44 : un coup qui touche plusieurs combattants ne les fait plus tous sursauter à la
## même image. Les réactions partent en vague, du plus proche de l'attaquant au plus loin,
## « pas » s l'une après l'autre (« max » s au plus) : chacun encaisse à son tour, on lit
## l'onde du coup traverser le groupe. Une seule cible : rien ne change. Mouvement réduit :
## tous ensemble. Réglages [D] : `presentation.json` → « reactions_groupe ».


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("reactions_groupe", {})


## Délai (s réelles) avant la réaction de chaque uid de [param uids] ; vide = tout de suite.
static func delays(stage: BattleStage, source_uid: String, uids: Array) -> Dictionary:
	var out := {}
	var spec := settings()
	if uids.size() < 2 or stage.reduced_motion or not bool(spec.get("actif", true)):
		return out
	var source := stage.figure(source_uid)
	var origin := source.global_position if source != null else Vector3.INF
	var ordered := uids.duplicate()
	if origin != Vector3.INF:
		ordered.sort_custom(func(a: Variant, b: Variant) -> bool:
			return _distance(stage, String(a), origin) < _distance(stage, String(b), origin))
	var step := float(spec.get("pas", 0.04)) / maxf(stage.speed, 0.01)
	var cap := float(spec.get("max", 0.16)) / maxf(stage.speed, 0.01)
	for i in ordered.size():
		out[String(ordered[i])] = minf(step * i, cap)
	return out


## Joue le coup reçu de [param uid] après [param delay] s (tout de suite si 0).
static func play_hit(stage: BattleStage, uid: String, strong: bool, source_uid: String,
		delay: float) -> void:
	if delay <= 0.0 or not stage.is_inside_tree():
		stage.play_hit(uid, strong, source_uid)
		return
	# Méthode liée plutôt qu'une lambda : si la scène disparaît avant le délai, la connexion
	# tombe avec elle (une lambda qui capture la scène libérée lève une erreur).
	stage.get_tree().create_timer(delay, false).timeout.connect(
		stage.play_hit.bind(uid, strong, source_uid), CONNECT_ONE_SHOT)


static func _distance(stage: BattleStage, uid: String, origin: Vector3) -> float:
	var f := stage.figure(uid)
	return f.global_position.distance_to(origin) if f != null else INF
