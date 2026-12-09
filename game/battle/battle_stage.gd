class_name BattleStage
extends Node3D
## Le combat sur place (bible UI/UX) : les deux camps face à face, la caméra en trois quarts
## pour les voir tous, les anneaux TURQUOISE au sol sous les cibles proposées, et le geste du
## combat joué court (élan, impact, retour ≤ 1,2 s) avec arrêt sur l'impact et secousse.
## Kamé est son vrai modèle ; les autres sont des volumes neutres tant que leur modèle n'existe
## pas (règle 10 : ils servent à valider la technique, pas le rendu).

## Lignes des camps sur l'axe x (les alliés à gauche, les ennemis à droite) [D].
const ALLY_LINE: float = -2.6
const ENEMY_LINES := {"avant": 1.2, "arriere": 4.3}

var camera: Camera3D
## Vitesse des animations (Réglages ×1, ×1,5, ×2 ; les tests et le bot vont bien plus vite).
var speed: float = 1.0
var _figures: Dictionary = {}
var _rings: Dictionary = {}
var _home: Dictionary = {}


## Pose les combattants de [param battle] et la caméra.
func build(battle: Battle) -> void:
	_environment()
	var counts := {Combatant.ALLY: 0, "avant": 0, "arriere": 0}
	for c in battle.fighters:
		var pos: Vector3
		if c.is_ally():
			var i: int = counts[Combatant.ALLY] if c.active else 0
			pos = Vector3(ALLY_LINE - 1.25 * i, 0, 1.3 - i * 1.3)
			if c.active:
				counts[Combatant.ALLY] += 1
		else:
			var i: int = counts[c.row]
			pos = Vector3(float(ENEMY_LINES.get(c.row, 1.6)) + 1.3 * i, 0,
				(1.6 if c.row == "avant" else -0.6) - i * 1.5)
			counts[c.row] += 1
		var figure := _figure(c, battle.catalog.fighters.get(c.base_id, {}))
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
	camera = Camera3D.new()
	camera.fov = 44.0
	add_child(camera)
	camera.look_at_from_position(Vector3(-0.2, 4.6, 10.0), Vector3(0.6, 0.6, -0.6), Vector3.UP)
	camera.current = true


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
	var tw := create_tween()
	tw.tween_property(f, "position", goal, 0.28 / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	on_impact.call()
	await _pause(0.06)
	var back := create_tween()
	back.tween_property(f, "position", home.origin, 0.32 / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await back.finished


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
	_flash(f)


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


func _flash(f: Node3D) -> void:
	for mesh: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.WHITE
		mat.emission_enabled = true
		mat.emission = UiTokens.color("BRAISE")
		mesh.material_overlay = mat
		get_tree().create_timer(0.09 / speed).timeout.connect(func() -> void:
			if is_instance_valid(mesh):
				mesh.material_overlay = null)


func _figure(c: Combatant, profile: Dictionary) -> Node3D:
	var height := float(profile.get("taille", 1.6))
	var root := Node3D.new()
	root.name = c.uid.replace("#", "_")
	root.set_meta("taille", height)
	if String(profile.get("figure", "")) == "kame":
		root.add_child(KameModel.new())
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
