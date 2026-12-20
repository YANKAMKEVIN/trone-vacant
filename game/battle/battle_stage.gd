class_name BattleStage
extends Node3D
## Terrain du combat : vrais modèles, anneaux de sélection, effets et caméra en trois quarts.
## Les déplacements, appuis et réactions corporelles gardent chacun leur chronologie.

var camera: Camera3D
## Effets des techniques ([BattleFx]), posés dans le repère du terrain.
var fx: BattleFx
## Vitesse des animations (Réglages ×1, ×1,5, ×2 ; les tests et le bot vont bien plus vite).
var speed: float = 1.0
## Mouvements réduits : pas de secousse (accessibilité).
var reduced_motion: bool = false
var _figures: Dictionary = {}
var _rings: Dictionary = {}
var _home: Dictionary = {}
var _shake: Tween
var rest_offset: float = 0.0  ## cadrage latéral, gardé après une secousse
## Réglages de caméra du lieu (salle étroite…), sur ceux de `presentation.json`.
var camera_override: Dictionary = {}


## Pose les combattants de [param battle] et la caméra, dans le repère du nœud : les alliés à
## gauche (−x), les ennemis à droite (+x), la caméra en trois quarts vers −z. [param own_world] :
## arène d'essai avec son sol et sa lumière ; sinon le combat se joue dans le lieu qui l'entoure.
func build(battle: Battle, own_world: bool = true) -> void:
	if own_world:
		_environment()
	var spots := layout(battle)
	for c in battle.fighters:
		var pos: Vector3 = spots[c.uid]
		var profile: Dictionary = battle.catalog.fighters.get(c.base_id, {})
		var figure := _make_figure(c, profile)
		figure.set_meta("immobile", bool(profile.get("immobile", false)))
		figure.position = pos
		figure.rotation.y = -PI / 2.0 if c.is_ally() else PI / 2.0
		figure.visible = c.active
		add_child(figure)
		BattleEquipment.equip(figure, c.weapon, c.base_id)
		if not self is BattleStage2D:
			BattleHitReaction.of(figure)
		_figures[c.uid] = figure
		_home[c.uid] = figure.transform
		var ring := _ring()
		ring.position = pos + Vector3(0, 0.02, 0)
		add_child(ring)
		_rings[c.uid] = ring
	camera = Camera3D.new()
	camera.fov = float(camera_spec().get("champ", 50.0))
	add_child(camera)
	camera.transform = base_frame(battle)
	camera.current = true
	fx = _new_fx()
	fx.name = "Effets"
	fx.camera = camera
	fx.speed = speed
	fx.reduced_motion = reduced_motion
	fx.load = BattleStaging.shared().load_for(Graphics.tier)
	add_child(fx)
	fx.prewarm()
	BattleMotionWarm.prepare(battle, _figures)
	AuthoredDuel3D.initial(self, battle)
## Effets du combat (le 2D a les siens).
func _new_fx() -> BattleFx:
	return BattleFx.new()


## Place de chaque combattant dans le repère du terrain (uid → position) : les alliés à gauche
## (−x), les ennemis à droite (+x) en deux rangs, l'arrière dans les trous de l'avant ; les remplaçants à la place du premier allié.
static func layout(battle: Battle) -> Dictionary:
	var field: Dictionary = BattleSettings.presentation().get("terrain", {})
	var half := float(field.get("ecart_camps", 4.2)) / 2.0
	var ranks := float(field.get("ecart_rangs", 1.6))
	var gap := float(field.get("espacement", 1.4))
	var echelon := float(field.get("echelon", 0.9))
	var counts := {"allies": 0, "avant": 0, "arriere": 0}
	var spots := {}
	for c in battle.fighters:
		if c.is_ally():
			var i: int = counts["allies"] if c.active else 0
			spots[c.uid] = Vector3(-half - 0.9 * i, 0, 1.2 - i * gap)
			if c.active:
				counts["allies"] += 1
		else:
			var i: int = counts[c.row]
			var back := c.row == "arriere"
			# Le rang arrière se place dans les trous du rang avant, vu de la caméra (lot A6).
			var z := 1.4 - i * gap if not back else 1.4 - (i + 0.5) * gap - float(field.get("decalage_rang", 0.3))
			spots[c.uid] = Vector3(half + echelon * i + (ranks if back else 0.0), 0, z)
			counts[c.row] += 1
	var encounter: Dictionary = battle.catalog.encounters.get(battle.encounter_id, {})
	var positions: Dictionary = encounter.get("presentation", {}).get("positions", {})
	for uid: String in positions:
		var at: Array = positions[uid]
		if spots.has(uid) and at.size() == 3:
			spots[uid] = Vector3(float(at[0]), float(at[1]), float(at[2]))
	return spots


## Réglages de caméra (`presentation.json`), avec la limite du lieu : son ancien `recul`
## (salle étroite) borne le recul du plan de base.
func camera_spec() -> Dictionary:
	var cam: Dictionary = (BattleSettings.presentation().get("camera", {}) as Dictionary).duplicate(true)
	if camera_override.has("recul"):
		cam["recul_max"] = minf(float(cam.get("recul_max", 8.0)), float(camera_override["recul"]))
	for key: String in camera_override:
		if key != "recul" and key != "hauteur":
			cam[key] = camera_override[key]
	return cam


## Plan de base ([BattleFraming]) : derrière le premier allié actif, le second et les ennemis
## actifs dans le cadre ; ramené devant un mur s'il en traverse un.
func base_frame(battle: Battle) -> Transform3D:
	var allies: Array = []
	var enemies: Array = []
	for c in battle.fighters:
		if c.active and _figures.has(c.uid):
			(allies if c.is_ally() else enemies).append(_body(c.uid))
	if allies.is_empty():
		return camera.transform
	var xf := BattleFraming.base(allies[0], allies.slice(1, 2), enemies, AuthoredDuel3D.framing(self, battle, camera_spec()), aspect())
	return clear_of_walls(xf, (allies[0]["pieds"] as Vector3) + Vector3.UP * float(allies[0]["taille"]))


## Plan du tour de l'allié [param uid] : la caméra se rapproche de lui.
func turn_frame(uid: String, battle: Battle) -> Transform3D:
	var enemies: Array = []
	for c in battle.side_of(Combatant.ENEMY):
		if _figures.has(c.uid) and (_figures[c.uid] as Node3D).visible:
			enemies.append(_body(c.uid))
	var me := _body(uid)
	var xf := BattleFraming.turn(me, enemies, AuthoredDuel3D.framing(self, battle, camera_spec()), aspect())
	return clear_of_walls(xf, (me["pieds"] as Vector3) + Vector3.UP * float(me["taille"]))


func aspect() -> float:
	if not is_inside_tree():
		return 16.0 / 9.0
	var rect := get_viewport().get_visible_rect().size
	return rect.x / rect.y if rect.y > 0.0 else 16.0 / 9.0


func _body(uid: String) -> Dictionary:
	var f: Node3D = _figures[uid]
	return BattleFraming.body((_home[uid] as Transform3D).origin, float(f.get_meta("taille", 1.6)))


## Une caméra [param xf] (repère du terrain) qui traverserait un mur du lieu entre elle et
## [param subject] est ramenée devant lui ; seuls les corps immobiles du décor comptent.
func clear_of_walls(xf: Transform3D, subject: Vector3) -> Transform3D:
	if not is_inside_tree():
		return xf
	var space := get_world_3d().direct_space_state
	var from := global_transform * subject
	var to := global_transform * xf.origin
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	var skip: Array[RID] = []
	for i in 6:
		query.exclude = skip
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return xf
		if not hit["collider"] is StaticBody3D:
			skip.append(hit["rid"])
			continue
		var at: Vector3 = global_transform.affine_inverse() * (hit["position"] as Vector3)
		var dir := (xf.origin - subject).normalized()
		return Transform3D(xf.basis, at - dir * 0.35)
	return xf


## Secousse de la caméra (coup reçu, critique) ; rien en mouvements réduits.
func shake(strength: float) -> void:
	if reduced_motion or camera == null or strength <= 0.0:
		return
	if _shake != null:
		_shake.kill()
	var length := float((BattleSettings.presentation().get("secousse", {}) as Dictionary).get(
		"duree", 0.18)) / speed
	_shake = create_tween()
	for i in 4:
		var k := strength * (1.0 - i / 4.0)
		_shake.tween_property(camera, "h_offset", rest_offset + k * (1 - 2 * (i % 2)), length / 5.0)
		_shake.parallel().tween_property(camera, "v_offset", k * 0.5 * (2 * (i % 2) - 1), length / 5.0)
	_shake.tween_property(camera, "h_offset", rest_offset, length / 5.0)
	_shake.parallel().tween_property(camera, "v_offset", 0.0, length / 5.0)


## Ralenti de tout le jeu ([param scale] de la vitesse) pendant [param seconds] réelles : coup
## décisif, entrée en combat. Rien en mouvements réduits. Toujours rendu à la sortie.
func slow_motion(scale: float, seconds: float) -> void:
	if reduced_motion or seconds <= 0.0 or not is_inside_tree():
		return
	Engine.time_scale = clampf(scale, 0.05, 1.0)
	get_tree().create_timer(seconds / speed, false, false, true).timeout.connect(
		Engine.set_time_scale.bind(1.0))


func _exit_tree() -> void:
	Engine.time_scale = 1.0


## Éclat BRAISE sur [param uid] (l'ennemi qui repère Kamé à l'entrée en combat).
func flare(uid: String) -> void:
	var f := figure(uid)
	if f != null:
		var seconds := float((BattleSettings.presentation().get("entree", {}) as Dictionary).get("eclat", 0.25))
		if not BattleWeaponTell3D.flare(self, uid, seconds): _flash(f, seconds)


func figure(uid: String) -> Node3D:
	return _figures.get(uid)


## Vrai si [param uid] reste planté pour frapper (« immobile » de son profil : poteau, mannequin).
func rooted(uid: String) -> bool:
	var f := figure(uid)
	return f != null and bool(f.get_meta("immobile", false))


## Place de [param uid] sur le terrain (sa position de départ, où il revient après un geste).
func home_of(uid: String) -> Transform3D:
	return _home.get(uid, Transform3D())


## Point au-dessus de la tête de [param uid], à l'écran (pour sa plaque et ses chiffres).
func head_on_screen(uid: String, lift: float = 0.35) -> Vector2:
	var f := figure(uid)
	if f == null or camera == null:
		return Vector2.ZERO
	return camera.unproject_position(f.global_position + Vector3.UP * (float(f.get_meta("taille", 1.6)) + lift))


## Allume les anneaux de [param uids] (choix de la cible), éteint les autres.
func show_rings(uids: Array[String]) -> void:
	for uid: String in _rings:
		(_rings[uid] as Node3D).visible = uid in uids


## Combattant sous le point [param screen] (toucher la cible directement), ou "".
func pick(screen: Vector2) -> String:
	var best := ""
	var best_d := 140.0
	for uid: String in _figures:
		var f: Node3D = _figures[uid]
		if not f.visible:
			continue
		var mid := camera.unproject_position(f.global_position + Vector3.UP * float(f.get_meta("taille", 1.6)) * 0.5)
		var d := mid.distance_to(screen)
		if d < best_d:
			best_d = d
			best = uid
	return best

## Joue sur [param uid] le geste de combat [param usage] ([CombatClips] : « frappe_lance »,
## « coup_recu »…) ; rend le temps (s, vitesse ×1) jusqu'à son impact, -1 si son modèle ne l'a
## pas.
func play_clip(uid: String, usage: String) -> float:
	var f := figure(uid)
	if f == null:
		return -1.0
	if usage in ["chute", "victoire"]:
		BattleFootwork.stop(f)
		BattleHitReaction.stop(f, true)
		AdultSpearReactions3D.cancel(f,true)
	BattleEquipment.update(f, usage)
	for child in f.get_children():
		if child.has_method("play_combat") and float(child.call("play_combat", usage, speed)) > 0.0:
			return float(child.call("combat_impact", usage)) if child.has_method("combat_impact") \
				else CombatClips.impact_of(usage)
	return -1.0

## Instant d'impact (s, ×1) du geste [param usage] si le modèle de [param uid] l'a, sinon -1.
func clip_impact(uid: String, usage: String) -> float:
	var f := figure(uid)
	if f == null:
		return -1.0
	for child in f.get_children():
		if child.has_method("combat_impact"):
			return float(child.call("combat_impact", usage))
	return -1.0

## Coup reçu : secousse et éclat ; critique = secousse plus forte.
func play_hit(uid: String, strong: bool, source_uid: String = "") -> void:
	var f := figure(uid)
	if f == null:
		return
	var reaction := BattleHitReaction.of(f) if not self is BattleStage2D else null
	if reaction != null:
		AdultSpearReactions3D.receive(self, uid)
		var source := figure(source_uid)
		reaction.play(source.global_position if source != null else Vector3.INF,
			strong, speed, reduced_motion)
	else:
		BattleHitReaction.legacy(self, uid, f, strong)
		_flash(f, 0.09)


func play_fall(uid: String) -> void:
	var f := figure(uid)
	if f != null and play_clip(uid, "chute") < 0.0:
		create_tween().tween_property(f, "scale", Vector3(1, 0.15, 1), 0.35 / speed)


func play_rise(uid: String) -> void:
	var f := figure(uid)
	if f != null:
		f.visible = true
		BattleHitReaction.stop(f)
		create_tween().tween_property(f, "scale", Vector3.ONE, 0.3 / speed)


func set_present(uid: String, present: bool) -> void:
	var f := figure(uid)
	if f != null:
		f.visible = present
		BattleHitReaction.stop(f, not present)
		f.scale = Vector3.ONE


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds / speed, false).timeout


func _flash(f: Node3D, seconds: float) -> void:
	for swarm: SwarmBody in f.find_children("*", "SwarmBody", true, false):
		swarm.flash(seconds / speed)
	for mesh: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.WHITE
		mat.emission_enabled = true
		mat.emission = UiTokens.color("BRAISE")
		mesh.material_overlay = mat
		# Méthode du maillage, pas une lambda : la connexion meurt avec lui si le combat s'arrête.
		get_tree().create_timer(seconds / speed, false).timeout.connect(
			mesh.set.bind("material_overlay", null))


## Corps visible d'un combattant ([BattleFigure]) ; aussi celui des ennemis qui montent la garde.
static func make_figure(c: Combatant, profile: Dictionary) -> Node3D:
	return BattleFigure.make(c, profile)


## Corps d'un combattant sur ce terrain (le jeu 2D le peint : [BattleStage2D]).
func _make_figure(c: Combatant, profile: Dictionary) -> Node3D:
	return make_figure(c, profile)


func _ring() -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.55
	torus.outer_radius = 0.66
	ring.mesh = torus
	ring.scale = Vector3(1, 0.08, 1)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = UiTokens.color("TURQUOISE")
	ring.material_override = mat
	ring.visible = false
	return ring


## Lieu d'essai : sol de pierre sombre, nuit indigo, une lune et deux braseros turquoise. Le
## combat de l'histoire se jouera dans le lieu de la rencontre (lot suivant).
func _environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("0c0f20")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("51626e")
	e.ambient_light_energy = 0.9
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("aab8e0")
	moon.light_energy = 0.9
	moon.shadow_enabled = true
	moon.rotation_degrees = Vector3(-55, 35, 0)
	add_child(moon)
	for x in [-5.5, 4.5]:
		var fire := OmniLight3D.new()
		fire.light_color = UiTokens.color("TURQUOISE")
		fire.light_energy = 2.5
		fire.omni_range = 9.0
		fire.position = Vector3(x, 2.2, -0.5)
		add_child(fire)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("2a2a33")
	mat.roughness = 0.95
	floor_mesh.material_override = mat
	add_child(floor_mesh)
