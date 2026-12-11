class_name BattleStage
extends Node3D
## Le combat sur place (bible UI/UX) : les deux camps face à face, la caméra en trois quarts
## pour les voir tous, les anneaux TURQUOISE au sol sous les cibles proposées, et le geste du
## combat joué court (élan, impact, retour ≤ 1,2 s) avec arrêt sur l'impact et secousse.
## Kamé est son vrai modèle ; les autres sont des volumes neutres tant que leur modèle n'existe
## pas (règle 10 : ils servent à valider la technique, pas le rendu).

## Esquive et parade : avant l'impact d'un coup gardé ([member impact_gate] fourni), l'élan
## s'allonge (`defense.json` → `anticipation_s`), le temps réel jusqu'à l'impact est annoncé, puis
## la porte est attendue juste avant l'impact. Mêmes noms que le futur BattleDirector.
signal impact_ahead(attacker_uid: String, target_uids: Array, seconds: float)

var camera: Camera3D
## Facultatif : `func(attacker_uid, target_uids) -> void` (await), attendu avant l'impact.
var impact_gate: Callable
## Cibles annoncées par [signal impact_ahead] (toutes celles d'un coup de zone).
var impact_targets: Array = []
## Vitesse des animations (Réglages ×1, ×1,5, ×2 ; les tests et le bot vont bien plus vite).
var speed: float = 1.0
## Mouvements réduits : pas de secousse (accessibilité).
var reduced_motion: bool = false
var _figures: Dictionary = {}
var _rings: Dictionary = {}
var _home: Dictionary = {}
var _shake: Tween
## Réglages de caméra propres au lieu (salle étroite : recul plus court), sur ceux de
## `presentation.json`.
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
		var figure := make_figure(c, battle.catalog.fighters.get(c.base_id, {}))
		figure.position = pos
		figure.rotation.y = -PI / 2.0 if c.is_ally() else PI / 2.0
		figure.visible = c.active
		add_child(figure)
		_figures[c.uid] = figure
		_home[c.uid] = figure.transform
		var ring := _ring()
		ring.position = pos + Vector3(0, 0.02, 0)
		add_child(ring)
		_rings[c.uid] = ring
	var cam: Dictionary = BattleSettings.presentation().get("camera", {}).duplicate()
	cam.merge(camera_override, true)
	camera = Camera3D.new()
	camera.fov = float(cam.get("champ", 44.0))
	add_child(camera)
	var shift := float(cam.get("decalage", 0.6))
	camera.position = Vector3(shift - 0.8, float(cam.get("hauteur", 4.4)), float(cam.get("recul", 8.6)))
	camera.look_at(global_transform * Vector3(shift, 0.6, -0.6), Vector3.UP)
	camera.current = true


## Place de chaque combattant dans le repère du terrain (uid → position) : les alliés à gauche
## (−x), les ennemis à droite (+x) en deux rangs ; les remplaçants à la place du premier allié.
static func layout(battle: Battle) -> Dictionary:
	var field: Dictionary = BattleSettings.presentation().get("terrain", {})
	var half := float(field.get("ecart_camps", 4.2)) / 2.0
	var ranks := float(field.get("ecart_rangs", 1.6))
	var gap := float(field.get("espacement", 1.4))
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
			spots[c.uid] = Vector3(half + 0.9 * i + (ranks if back else 0.0), 0,
				(1.4 if not back else -0.4) - i * gap)
			counts[c.row] += 1
	return spots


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
		_shake.tween_property(camera, "h_offset", k * (1 - 2 * (i % 2)), length / 5.0)
		_shake.parallel().tween_property(camera, "v_offset", k * 0.5 * (2 * (i % 2) - 1), length / 5.0)
	_shake.tween_property(camera, "h_offset", 0.0, length / 5.0)
	_shake.parallel().tween_property(camera, "v_offset", 0.0, length / 5.0)


## Ralenti de tout le jeu ([param scale] de la vitesse) pendant [param seconds] réelles : coup
## décisif, entrée en combat. Rien en mouvements réduits. Toujours rendu à la sortie.
func slow_motion(scale: float, seconds: float) -> void:
	if reduced_motion or seconds <= 0.0 or not is_inside_tree():
		return
	Engine.time_scale = clampf(scale, 0.05, 1.0)
	get_tree().create_timer(seconds / speed, true, false, true).timeout.connect(
		Engine.set_time_scale.bind(1.0))


func _exit_tree() -> void:
	Engine.time_scale = 1.0


## Éclat BRAISE sur [param uid] (l'ennemi qui repère Kamé à l'entrée en combat).
func flare(uid: String) -> void:
	var f := figure(uid)
	if f != null:
		_flash(f, float((BattleSettings.presentation().get("entree", {}) as Dictionary).get(
			"eclat", 0.25)))


func figure(uid: String) -> Node3D:
	return _figures.get(uid)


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


## Élan vers la cible puis retour ; [param on_impact] est appelé au moment du coup.
func play_strike(actor: String, target: String, on_impact: Callable) -> void:
	var f := figure(actor)
	var t := figure(target)
	if f == null:
		on_impact.call()
		return
	var home: Transform3D = _home[actor]
	var goal := home.origin
	if t != null and t != f:
		goal = home.origin.lerp(t.global_position, 0.55)
	var gate := impact_gate
	var targets := impact_targets.duplicate() if not impact_targets.is_empty() else [target]
	if gate.is_valid():
		await _wind_up(actor, f, home.origin, goal, targets)
	for child in f.get_children():
		if child is CharacterModel:
			(child as CharacterModel).play_once("attack")
	var tw := create_tween()
	tw.tween_property(f, "position", goal, 0.28 / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	if gate.is_valid():
		await gate.call(actor, targets)
	on_impact.call()
	await _pause(float(BattleSettings.presentation().get("arret_impact", 0.07)))
	var back := create_tween()
	back.tween_property(f, "position", home.origin, 0.32 / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await back.finished


## Élan lisible d'un coup qu'on peut parer : l'attaquant recule et brille, le temps jusqu'à
## l'impact est annoncé (élan + course, en secondes réelles).
func _wind_up(actor: String, f: Node3D, home: Vector3, goal: Vector3, targets: Array) -> void:
	var spec := BattleDefense.data()
	var lead := maxf(float(spec.get("anticipation_s", 0.6)) / speed,
		float(spec.get("anticipation_min_s", 0.45)))
	impact_ahead.emit(actor, targets, lead + 0.28 / speed)
	flare(actor)
	var back := home + (home - goal).normalized() * 0.35 if goal != home else home
	var tw := create_tween()
	tw.tween_property(f, "position", back, lead).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished


## Coup reçu : secousse et éclat ; critique = secousse plus forte.
func play_hit(uid: String, strong: bool) -> void:
	var f := figure(uid)
	if f == null:
		return
	var home: Vector3 = (_home[uid] as Transform3D).origin
	var amp := 0.16 if strong else 0.08
	var tw := create_tween()
	for i in 3:
		tw.tween_property(f, "position", home + Vector3(amp * (1 - 2 * (i % 2)), 0, 0), 0.04 / speed)
	tw.tween_property(f, "position", home, 0.05 / speed)
	_flash(f, 0.09)


func play_fall(uid: String) -> void:
	var f := figure(uid)
	if f != null:
		create_tween().tween_property(f, "scale", Vector3(1, 0.15, 1), 0.35 / speed)


func play_rise(uid: String) -> void:
	var f := figure(uid)
	if f != null:
		f.visible = true
		create_tween().tween_property(f, "scale", Vector3.ONE, 0.3 / speed)


func set_present(uid: String, present: bool) -> void:
	var f := figure(uid)
	if f != null:
		f.visible = present
		f.scale = Vector3.ONE


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds / speed).timeout


func _flash(f: Node3D, seconds: float) -> void:
	for mesh: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.WHITE
		mat.emission_enabled = true
		mat.emission = UiTokens.color("BRAISE")
		mesh.material_overlay = mat
		# Méthode du maillage, pas une lambda : la connexion meurt avec lui si le combat s'arrête.
		get_tree().create_timer(seconds / speed).timeout.connect(
			mesh.set.bind("material_overlay", null))


## Corps visible d'un combattant (aussi celui des ennemis qui montent la garde dans un lieu).
static func make_figure(c: Combatant, profile: Dictionary) -> Node3D:
	var height := float(profile.get("taille", 1.6))
	var root := Node3D.new()
	root.name = c.uid.replace("#", "_")
	root.set_meta("taille", height)
	var figure_id := String(profile.get("figure", ""))
	if figure_id == "kame":
		root.add_child(KameModel.new())
		return root
	var model := CharacterModel.create(figure_id) if figure_id != "" else null
	if model != null:
		root.add_child(model)
		return root
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = height
	capsule.radius = 0.24 if c.is_ally() else 0.3
	body.mesh = capsule
	body.position.y = height / 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("6d6252") if c.is_ally() else Color("4a2a26")
	mat.roughness = 0.85
	body.material_override = mat
	root.add_child(body)
	return root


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
