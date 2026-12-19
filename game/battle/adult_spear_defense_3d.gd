class_name AdultSpearDefense3D
extends Node
## Défense du corps réel, après le jugement existant ; prise et retour en garde continus.
const PATH := "res://data/battle/duel_adulte_defenses.json"
var figure: Node3D
var feet: BattleFootwork
var motion: Tween
var home: Vector3
var rate := 1.0

static func prepare(model: KameModel) -> void:
	var profiles:=DataFile.load_dict(PATH)
	for kind in ["esquive","parade","encaisser"]:
		AdultSpearClips3D.prepare(model,kind,profiles[kind])

static func defend(stage: BattleStage,kind: String,uid: String) -> bool:
	if not kind in ["esquive","parade","parade_parfaite"]: return false
	if not start(stage,uid,"esquive" if kind=="esquive" else "parade"): return false
	if kind!="esquive": stage.flare(uid)
	if kind=="parade_parfaite": stage.slow_motion(.35,.3)
	return true

static func hurt(stage: BattleStage,uid: String) -> void:
	var f:=stage.figure(uid)
	if f!=null and f.get_node_or_null("GesteAdulte")==null: start(stage,uid,"encaisser")

static func start(stage: BattleStage,uid: String,kind: String) -> bool:
	var battle:=AdultSpearReactions3D.context(stage)
	if battle==null or uid!="kame" or not AdultSpearDuel3D.matches(stage,battle,uid): return false
	var f:=stage.figure(uid)
	var initial:=f.position
	var previous:=f.get_node_or_null("DefenseAdulte") as AdultSpearDefense3D
	if previous!=null: initial=previous.home
	cancel(f)
	var spec: Dictionary=DataFile.load_dict(PATH)[kind]
	var model:=AuthoredCombat3D.body(f)
	var clip:=AdultSpearClips3D.prepare(model,kind,spec)
	AdultSpearClock3D.start(f,model,clip,stage.speed)
	var delta:=f.basis*AdultSpearClips3D.vector(spec.deplacement)
	if stage.reduced_motion: delta*=float(ReactionFeedback.data().corps.mouvements_reduits)
	var node:=AdultSpearDefense3D.new()
	node.name="DefenseAdulte"
	node.figure=f
	node.feet=BattleFootwork.of(f)
	node.home=initial
	node.rate=stage.speed
	f.add_child(node)
	node.feet.begin_guarded(initial+delta-f.position,float(f.get_meta("taille",1.7)))
	node.motion=node.create_tween()
	node.motion.tween_method(node.move.bind(f.position,initial+delta),0.0,1.0,float(spec.sortie_s)/node.rate)
	node.motion.tween_interval(float(spec.retenue_s)/node.rate)
	node.motion.tween_callback(node.feet.begin_guarded.bind(-delta,float(f.get_meta("taille",1.7))))
	node.motion.tween_method(node.move.bind(initial+delta,initial),0.0,1.0,
		(float(spec.duree_s)-float(spec.sortie_s)-float(spec.retenue_s))/node.rate)
	node.motion.tween_callback(node.feet.release.bind(node.rate))
	node.motion.tween_callback(node.queue_free)
	return true

static func cancel(f: Node3D) -> void:
	var node:=f.get_node_or_null("DefenseAdulte") as AdultSpearDefense3D
	if node==null: return
	if node.motion!=null and node.motion.is_valid(): node.motion.kill()
	BattleFootwork.stop(f)
	f.remove_child(node)
	node.queue_free()

func move(k: float,from: Vector3,to: Vector3) -> void:
	figure.position=from.lerp(to,smoothstep(0,1,k))
	feet.progress=k
