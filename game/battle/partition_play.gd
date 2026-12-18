class_name PartitionPlay
extends RefCounted
## Mise en scène d'un coup ennemi en plusieurs temps (voie A, lot A3, [BattleDefense] →
## `partitions.json`) pour [BattleDirector] : les feintes avant chaque coup (l'élan part puis se
## reprend), les temps qui suivent le premier (chacun annoncé, joué, jugé à son impact), le coup
## au sol (onde), et la focale qui se resserre juste avant chaque impact défendable.

var director: BattleDirector
## Groupes : {feintes: n, genre: "coup" | "sol"} ; un temps qui frappe, précédé de ses feintes.
var groups: Array[Dictionary] = []
## Temps en cours (0 : le premier coup, joué par le directeur).
var index: int = 0
var _spec: Dictionary
var _fov: float = 0.0
var _focal_tween: Tween


func _init(director_: BattleDirector, technique: String) -> void:
	director = director_
	_spec = BattleDefense.partitions()
	var feints := 0
	for beat: Dictionary in BattleDefense.beats(technique):
		var kind := String(beat.get("geste", "coup"))
		if kind == "feinte":
			feints += 1
		else:
			groups.append({"feintes": feints, "genre": kind})
			feints = 0
	if groups.is_empty():
		groups.append({"feintes": 0, "genre": "coup"})


func feint_s() -> float:
	return float(_spec.get("feinte_s", 0.5))


## Durée (s, ×1) des feintes avant le temps [param k].
func feints_before(k: int) -> float:
	return int(groups[mini(k, groups.size() - 1)]["feintes"]) * feint_s()


func kind_of(k: int) -> String:
	return String(groups[mini(k, groups.size() - 1)]["genre"])


## Joue les feintes avant le temps [param k] : l'élan part, s'arrête, recule d'un pas.
func play_feints(actor: String, k: int) -> void:
	var f := director.stage.figure(actor)
	for i in int(groups[mini(k, groups.size() - 1)]["feintes"]):
		if f == null:
			return
		director._attack_clip(f, actor)
		var home := f.position
		var tw := f.create_tween()
		tw.tween_interval(feint_s() * 0.45 / director.speed)
		tw.tween_property(f, "position", home + Vector3(0, 0, 0.12), feint_s() * 0.3 / director.speed)
		tw.tween_property(f, "position", home, feint_s() * 0.25 / director.speed)
		await director._wait(feint_s())


## Les temps après le premier : pause, annonce, feintes, élan du clip, focale, jugement.
func play_rest(actor: String, targets: Array[String], contact: Callable = Callable()) -> void:
	var f := director.stage.figure(actor)
	for k in range(1, groups.size()):
		index = k
		var pause := float(_spec.get("pause_s", 0.35))
		if AdultSabreDuel3D.applies(director, actor): pause = float(AdultSabreDuel3D.data().pause_coups_s)
		await director._wait(pause)
		if f == null or not director.impact_gate.is_valid():
			return
		var step := BattleFollow.spec(director, actor, k)
		director.impact_ahead.emit(actor, director.impact_targets if not director.impact_targets.is_empty()
			else targets,
			(feints_before(k) + float(step.contact) + float(step.voyage)) / director.speed)
		await play_feints(actor, k)
		focus_before(float(step.contact) + float(step.voyage))
		await BattleFollow.play(director, actor, targets, k)
		strike_fx(targets, k)
		if contact.is_valid():
			contact.call(k)
		await director.impact_gate.call(actor, targets)
		release()


## Onde au sol sous les cibles d'un coup au sol.
func strike_fx(targets: Array[String], k: int) -> void:
	if kind_of(k) != "sol":
		return
	Audio.play_sound("onde")
	for uid in targets:
		director.fx.spawn("onde", director._feet(uid), Color("e2c27a"))


## Focale : le champ de la caméra se resserre [code]focale.avant_s[/code] avant l'impact prévu dans
## [param seconds] (×1), puis [method release] le rend.
func focus_before(seconds: float) -> void:
	var cam := director.stage.camera
	if cam == null or director.cam.reduced_motion:
		return
	var spec: Dictionary = _spec.get("focale", {})
	if _fov <= 0.0:
		_fov = cam.fov
	var lead := float(spec.get("avant_s", 0.25))
	if _focal_tween != null:
		_focal_tween.kill()
	_focal_tween = cam.create_tween()
	_focal_tween.tween_interval(maxf(0.0, seconds - lead) / director.speed)
	_focal_tween.tween_property(cam, "fov", _fov * float(spec.get("champ", 0.9)), lead / director.speed) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)


func release() -> void:
	var cam := director.stage.camera
	if cam == null or _fov <= 0.0:
		return
	if _focal_tween != null:
		_focal_tween.kill()
	_focal_tween = cam.create_tween()
	_focal_tween.tween_property(cam, "fov", _fov, 0.2 / director.speed)


## Une liée annonce son premier impact avant sa cinématique pour le timing offensif.
static func announce_linked(director_: BattleDirector, beats: Array, actor: String,
		targets: Array[String]) -> void:
	if not director_.impact_gate.is_valid():
		return
	var lead := director_._read_lead()
	for beat: Dictionary in beats:
		if beat.get("impact", false):
			director_.impact_ahead.emit(actor, targets, lead + float(beat.a) / director_.speed)
			break
	await director_._readable_windup(actor, targets[0] if not targets.is_empty() else actor, lead)


## Le délai appartient à la scène : la quitter annule aussi sa continuation.
static func wait_span(stage_: BattleStage, seconds: float) -> void:
	if seconds <= 0.0:
		return
	var timer := stage_.create_tween()
	timer.tween_interval(seconds)
	await timer.finished


static func retime_linked(director_: BattleDirector, beats: Array, now: float) -> void:
	for beat: Dictionary in beats:
		if beat.get("impact", false):
			director_.impact_retimed.emit(maxf(0.0, float(beat.a) - now) / director_.speed)
			return
