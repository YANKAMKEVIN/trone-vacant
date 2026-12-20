class_name SpearDuel2D
extends RefCounted
## Premier duo peint : portée des lances et pieds porteurs, sans translation de garde.


static func sprite(stage: BattleStage, uid: String) -> Sprite3D:
	var figure := stage.figure(uid)
	return figure.get_node_or_null("Peint") as Sprite3D if figure != null else null


## Le premier Kamé à la lance et le premier lancier se placent à portée avant le combat.
static func arrange(stage: BattleStage2D, battle: Battle) -> void:
	if not stage.reference_lance:
		return
	var pair: Array[String] = []
	for side in [Combatant.ALLY, Combatant.ENEMY]:
		for c in battle.side_of(side):
			var body := sprite(stage, c.uid)
			if c.active and (c.weapon == "lance" or c.side == Combatant.ENEMY) \
					and not SpearReference2D.profile(body).is_empty():
				pair.append(c.uid)
				break
	if pair.size() != 2:
		return
	var a := sprite(stage, pair[0])
	var b := sprite(stage, pair[1])
	var reach_a := _shortest_reach(a) + absf(SpearReference2D.offset(b, "cible").x)
	var reach_b := _shortest_reach(b) + absf(SpearReference2D.offset(a, "cible").x)
	var gap := minf(reach_a, reach_b) * float(SpearReference2D.data().marge_portee)
	for index in 2:
		var leader := stage.figure(pair[index])
		var side := -1.0 if index == 0 else 1.0
		var shift := side * gap * 0.5 + stage.shift_x - leader.position.x
		for c in battle.side_of(Combatant.ALLY if index == 0 else Combatant.ENEMY):
			var figure := stage.figure(c.uid)
			figure.position.x += shift
			stage._home[c.uid] = figure.transform
			(stage._rings[c.uid] as Node3D).position.x = figure.position.x
		leader.set_meta("duel_lance_peint", true)


static func applies(d: BattleDirector, uid: String, target: String, gesture: String) -> bool:
	return d.stage is BattleStage2D and gesture in ["melee", "estoc", "charge_longue"] \
		and enabled(d.stage, uid) and enabled(d.stage, target) \
		and not SpearReference2D.profile(sprite(d.stage, uid)).is_empty()


## Le rangement d'un groupe peut rapprocher le premier garde après arrange(). Garder
## la cible sur le segment main–pointe dans les DEUX sens, sans déplacer un corps en attaque.
## Seul le rang allié est translaté, d'un bloc : pas de chevauchement ajouté entre voisins.
static func settle_contact(stage: BattleStage2D, battle: Battle) -> void:
	var pair: Array[String] = []
	for side in [Combatant.ALLY, Combatant.ENEMY]:
		for c in battle.side_of(side):
			if enabled(stage, c.uid):
				pair.append(c.uid)
				break
	if pair.size() != 2:
		return
	var a := stage.figure(pair[0])
	var b := stage.figure(pair[1])
	var ah := point(stage, pair[0], "main", "frappe").x - a.position.x
	var at := point(stage, pair[0], "pointe", "frappe").x - a.position.x
	var bh := point(stage, pair[1], "main", "frappe").x - b.position.x
	var bt := point(stage, pair[1], "pointe", "frappe").x - b.position.x
	var ac := point(stage, pair[0], "cible").x - a.position.x
	var bc := point(stage, pair[1], "cible").x - b.position.x
	var low := maxf(minf(ah, at) - bc, ac - maxf(bh, bt))
	var high := minf(maxf(ah, at) - bc, ac - minf(bh, bt))
	# La plus courte des trois silhouettes doit aussi atteindre la cible en duel isolé.
	for pose in _strike_poses(sprite(stage, pair[0])):
		var hand := point(stage, pair[0], "main", pose).x - a.position.x
		var tip := point(stage, pair[0], "pointe", pose).x - a.position.x
		low = maxf(low, minf(hand, tip) - bc)
		high = minf(high, maxf(hand, tip) - bc)
	for pose in _strike_poses(sprite(stage, pair[1])):
		var hand := point(stage, pair[1], "main", pose).x - b.position.x
		var tip := point(stage, pair[1], "pointe", pose).x - b.position.x
		low = maxf(low, ac - maxf(hand, tip))
		high = minf(high, ac - minf(hand, tip))
	if low + 0.04 > high:
		return  # peintures sans portée commune : le test de contact doit le signaler
	var gap := b.position.x - a.position.x
	var shift := gap - clampf(gap, low + 0.02, high - 0.02)  # marge peinte [D] 2 cm
	var limit := RankSpacing2D.side_limit(-1.0, stage.view_half_width(), BattleStage2D.EDGE)
	for c in battle.side_of(Combatant.ALLY):
		var figure := stage.figure(c.uid)
		if figure.position.x + shift < -limit:
			return  # ne pas couper un allié pour corriger le premier duo
	for c in battle.side_of(Combatant.ALLY):
		var figure := stage.figure(c.uid)
		figure.position.x += shift
		stage._home[c.uid] = figure.transform
		(stage._rings[c.uid] as Node3D).position.x = figure.position.x


static func enabled(stage: BattleStage, uid: String) -> bool:
	var figure := stage.figure(uid)
	return figure != null and bool(figure.get_meta("duel_lance_peint", false)) \
		and not SpearReference2D.profile(sprite(stage, uid)).is_empty()


static func play(d: BattleDirector, uid: String, target: String) -> float:
	d.stage.figure(target).set_meta("lancier_en_face", uid)
	var marker := maxf(d._attack_clip(d.stage.figure(uid), uid), 0.0)
	var contact := d.stage.create_tween()
	contact.tween_interval(marker / d.speed)
	d._contacts[uid] = contact
	return marker


static func retreat(d: BattleDirector, uid: String) -> bool:
	return d.stage is BattleStage2D and enabled(d.stage, uid) \
		and d.stage.figure(uid).position.is_equal_approx(d.stage.home_of(uid).origin)


static func wait_return(d: BattleDirector, uid: String) -> void:
	if not enabled(d.stage, uid):
		return
	var body := sprite(d.stage, uid)
	var token := int(body.get_meta("geste_peint", 0))
	# Le coup a déjà atteint son marqueur : seuls la tenue et le réarmement restent à montrer.
	var tw := d.stage.create_tween()
	var recovery := float(body.get_meta("reprise_peinte_s",
		CombatPoses2D.HOLD_STRIKE + float(SpearReference2D.data().reprise_s)))
	tw.tween_interval(recovery / d.speed)
	await tw.finished
	if token == int(body.get_meta("geste_peint", 0)):
		CombatPoses2D.show(body, "garde")


static func point(stage: BattleStage, uid: String, key: String,
		pose: String = "garde") -> Vector3:
	var body := sprite(stage, uid)
	var delta := SpearReference2D.offset(body, key, pose)
	return stage.figure(uid).position + stage.camera.basis.x * delta.x \
		+ stage.camera.basis.y * delta.y


## Point du segment peint qui traverse la cible : effets sur la lame, pas au centre des pieds.
static func contact(d: BattleDirector, actor: String, target: String) -> Vector3:
	var pose := str(sprite(d.stage, actor).get_meta("frappe_peinte", "frappe"))
	var a := point(d.stage, actor, "main", pose)
	var b := point(d.stage, actor, "pointe", pose)
	var x := point(d.stage, target, "cible").x
	var length := b.x - a.x
	var t := clampf((x - a.x) / length, 0.0, 1.0) if absf(length) > 0.001 else 1.0
	return a.lerp(b, t)


static func effect_feet(d: BattleDirector, actor: String, uid: String) -> Vector3:
	if not d.stage is BattleStage2D:
		return d._feet(uid)
	if not enabled(d.stage, actor) or not enabled(d.stage, uid):
		return d._feet(uid)
	return contact(d, actor, uid) - Vector3.UP * d._height(uid) * 0.6


static func defend(stage: BattleStage, type: String, uid: String) -> bool:
	if not stage is BattleStage2D or not enabled(stage, uid):
		return false
	if not type in ["parade", "parade_parfaite"]:
		return false
	stage.play_clip(uid, "parade")
	var source := str(stage.figure(uid).get_meta("lancier_en_face", ""))
	if enabled(stage, source):
		stage.play_clip(source, "parade")
	_spark(stage, point(stage, uid, "bloc", "parade"), stage.speed, "parade")
	if type == "parade_parfaite":
		stage.slow_motion(0.35, 0.3)
	return true


static func basic(d: BattleDirector, uid: String) -> bool:
	if not d.stage is BattleStage2D:
		return false
	return enabled(d.stage, uid) and d._motion_id in ["frapper_lance", "frapper_garde", "percee", "balayage", "taillade", "conduit_pointe", "conduit_frappe"]


## Petit éclat peint au contact ; pas de halo blanc qui cache l'arme et le visage.
static func impact(d: BattleDirector, actor: String, target: String) -> bool:
	if not d.stage is BattleStage2D or not enabled(d.stage, actor) or not enabled(d.stage, target):
		return false
	if not d._motion_id in ["frapper_lance", "frapper_garde", "percee", "balayage", "taillade", "conduit_pointe", "conduit_frappe"]:
		return false
	_spark(d.stage, contact(d, actor, target), d.speed, d._motion_id,
		-1.0 if d.stage.figure(actor).position.x > d.stage.figure(target).position.x else 1.0)
	return true


static func _spark(stage: BattleStage, at: Vector3, rate: float, usage: String = "",
		side: float = 1.0) -> void:
	var spec: Dictionary = SpearReference2D.data().impact.duplicate(true)
	spec.merge(SpearReference2D.data().get("impacts_techniques", {}).get(usage, {}), true)
	var spark := CPUParticles3D.new()
	spark.name = "ContactPeint"
	spark.emitting = false
	spark.one_shot = true
	spark.explosiveness = 1.0
	spark.amount = int(spec.nombre) / (2 if stage.reduced_motion else 1)
	spark.lifetime = float(spec.duree_s)
	spark.speed_scale = rate
	spark.direction = stage.camera.basis.x * side
	spark.spread = float(spec.get("dispersion", 180.0))
	spark.gravity = Vector3.ZERO
	spark.initial_velocity_min = float(spec.vitesse_m_s) * 0.4
	spark.initial_velocity_max = float(spec.vitesse_m_s)
	spark.color = Color(str(spec.couleur))
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * float(spec.taille_m)
	var mat := BattleFx2D.painted(FxPainted.texture("particules", "etincelles"))
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	quad.material = mat
	spark.mesh = quad
	spark.position = at
	stage.fx.add_child(spark)
	spark.emitting = true
	stage.get_tree().create_timer(float(spec.duree_s) / rate + 0.1, false).timeout.connect(spark.queue_free)


static func _strike_poses(body: Sprite3D) -> Array[String]:
	var poses: Array[String] = ["frappe"]
	var sheet: Dictionary = body.get_meta("planche_combat", {})
	for name_: String in ["percee", "balayage_frappe"]:
		if sheet.get("poses_complementaires", {}).get("gestes", {}).has(name_):
			poses.append(name_)
	var who := str(body.get_meta("figure", ""))
	var section := "attaques_conduit" if who == "porte_conduit" else "attaques_garde"
	if who in ["garde_essomba", "porte_conduit"]:
		for id: String in SpearReference2D.data().get(section, {}):
			if id in ["conduit_charge", "conduit_purge"]:
				continue
			var recipe: Dictionary = SpearReference2D.data()[section][id]
			var pose := str(recipe.frappe)
			if not pose in poses:
				poses.append(pose)
	return poses


static func _shortest_reach(body: Sprite3D) -> float:
	var reach := INF
	for pose in _strike_poses(body):
		reach = minf(reach, absf(SpearReference2D.offset(body, "pointe", pose).x))
	return reach
