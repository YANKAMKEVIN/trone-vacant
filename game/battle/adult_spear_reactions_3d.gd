class_name AdultSpearReactions3D
extends Node
## Le garde absorbe le geste identifié au vrai contact, puis retrouve son appui courant.
const PATH := "res://data/battle/duel_adulte_reactions.json"
var figure: Node3D
var feet: BattleFootwork
var motion: Tween
var home: Vector3
var rate := 1.0

static func context(stage: BattleStage) -> Battle:
	return stage.get_meta("duel_adulte_battle") as Battle if stage.has_meta("duel_adulte_battle") else null

static func mark(d: BattleDirector,actor: String,targets: Array[String]) -> void:
	for uid in targets:
		var f:=d.stage.figure(uid)
		if f!=null and f.has_meta("reaction_duel_adulte"): f.remove_meta("reaction_duel_adulte")
	var projection := AdultSpearDuel3D.adult_spear(d.stage,d.battle,actor) \
		and SpearProjection3D.applies(d,actor,d._motion_id)
	var mass := AdultMasseDuel3D.applies(d,actor)
	if not projection and not mass and not AdultSpearDuel3D.attacks(d,actor,d._motion_gesture): return
	var profiles:=DataFile.load_dict(PATH).duplicate(true)
	if projection: profiles[d._motion_id]=SpearProjection3D.data(d._motion_id).reaction
	if mass: profiles[d._motion_id]=AdultMasseDuel3D.data()[d._motion_id].reaction
	if not profiles.has(d._motion_id): return
	for uid in targets:
		if d.battle.find(uid).base_id=="garde_essomba":
			d.stage.figure(uid).set_meta("reaction_duel_adulte",profiles[d._motion_id])

static func receive(stage: BattleStage,uid: String) -> void:
	var battle:=context(stage)
	if battle==null: return
	var f:=stage.figure(uid)
	if uid=="kame":
		if AdultSpearDuel3D.matches(stage,battle): AdultSpearDefense3D.hurt(stage,uid)
		return
	if f==null or not f.has_meta("reaction_duel_adulte"): return
	if not AdultSpearDuel3D.adult_spear(stage,battle) and not AdultMasseDuel3D.matches(stage,battle): return
	cancel(f)
	var spec: Dictionary=f.get_meta("reaction_duel_adulte")
	var away:=ImpactResponse.away(f.global_position,stage.figure("kame").global_position,f.global_basis)
	var world:=away*float(spec.recul_m)+Vector3.UP.cross(away)*float(spec.cote_m)
	if stage.reduced_motion: world*=float(ReactionFeedback.data().corps.mouvements_reduits)
	var delta:=stage.global_basis.inverse()*world
	if delta.length_squared()<.00001: return
	var node:=AdultSpearReactions3D.new()
	node.name="ReculAdulte"
	node.figure=f
	node.feet=BattleFootwork.of(f)
	node.home=f.position
	node.rate=stage.speed
	f.add_child(node)
	node.feet.begin_guarded(delta,float(f.get_meta("taille",1.7)))
	node.motion=node.create_tween()
	node.motion.tween_method(node.move.bind(node.home,node.home+delta),0.0,1.0,.13/node.rate)
	node.motion.tween_interval(float(spec.retenue_s)/node.rate)
	node.motion.tween_callback(node.feet.begin_guarded.bind(-delta,float(f.get_meta("taille",1.7))))
	node.motion.tween_method(node.move.bind(node.home+delta,node.home),0.0,1.0,float(spec.reprise_s)/node.rate)
	node.motion.tween_callback(node.feet.release.bind(node.rate))
	node.motion.tween_callback(node.queue_free)

static func cancel(f: Node3D,terminal: bool=false) -> void:
	if terminal and f.has_meta("reaction_duel_adulte"): f.remove_meta("reaction_duel_adulte")
	AdultSpearDefense3D.cancel(f)
	var node:=f.get_node_or_null("ReculAdulte") as AdultSpearReactions3D
	if node==null: return
	if node.motion!=null and node.motion.is_valid(): node.motion.kill()
	BattleFootwork.stop(f)
	f.remove_child(node)
	node.queue_free()

func move(k: float,from: Vector3,to: Vector3) -> void:
	figure.position=from.lerp(to,smoothstep(0,1,k))
	feet.progress=k
