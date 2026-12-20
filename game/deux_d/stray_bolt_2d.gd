class_name StrayBolt2D
extends Node3D
## L'éclair involontaire d'un moment écrit (`data/deux_d/eclairs.json`) : la personne qui le
## lâche paraît derrière les alliés, ses mains s'illuminent, la foudre part d'elle et frappe la
## cible (« cibles » : « tous », chaque ennemi encore là), qui reste parcourue d'arcs. Ni incantation ni visée : elle
## sursaute et recule, surprise. Mouvements réduits : ni flash plein écran ni secousse.

const DATA: String = "res://data/deux_d/eclairs.json"
## Temps du moment (s, à ×1) [D] : elle paraît, ses mains s'allument, puis la foudre tombe.
const ARRIVE: float = 0.3
const CHARGE: float = 0.35
const STRIKE: float = 0.75
const SETTLE: float = 0.25
## Flèche de la trajectoire (m) : elle passe au-dessus des visages alliés.
const RISE: float = 0.75
## Redessin du zigzag pendant la frappe (s).
const FLICKER: float = 0.07
const BEHIND: float = 0.85
const EDGE: float = 0.6
const CORE: Color = Color(1.0, 1.0, 1.0, 1.0)
const GLOW: Color = Color(0.45, 0.78, 1.0, 0.55)
const HALO: Texture2D = preload("res://assets/fx/lueur.webp")

var stage: BattleStage2D
var source: Node3D
var targets: Array[Combatant] = []
var _rng := RandomNumberGenerator.new()


## Durée totale du moment (s, à ×1).
static func length() -> float:
	return ARRIVE + CHARGE + STRIKE + SETTLE


## Les réglages du moment [param id], vides s'il ne lance pas d'éclair.
static func spec(id: String) -> Dictionary:
	var entry: Variant = DataFile.load_dict(DATA).get(id, {})
	return entry if entry is Dictionary else {}


## Depuis le combat : lance l'éclair du moment s'il en a un sur un terrain peint ; rend sa durée
## (s, à ×1), 0 sinon (le 3D a sa propre mise en scène).
static func play(on: BattleStage, id: String, struck: Combatant, foes: Array[Combatant]) -> float:
	if not on is BattleStage2D or cast(on, id, struck, foes) == null:
		return 0.0
	return length()


static func cast(on: BattleStage2D, id: String, struck: Combatant,
		foes: Array[Combatant] = []) -> StrayBolt2D:
	var data := spec(id)
	if data.is_empty():
		return null
	var aimed: Array[Combatant] = []
	for c: Combatant in (foes if String(data.get("cibles", "")) == "tous" else [struck]):
		if c != null and _shown(on, c.uid):
			aimed.append(c)
	if aimed.is_empty():
		return null
	var bolt := StrayBolt2D.new()
	bolt.name = "Eclair"
	bolt.stage = on
	bolt.targets = aimed
	on.add_child(bolt)
	bolt.source = bolt._bring(String(data.get("source", "")))
	bolt._run(String(data.get("son", "")))
	return bolt


## Vrai si le corps se voit encore : un vaincu s'est effacé (transparent), et l'éclat d'un coup
## le ferait reparaître.
static func _shown(on: BattleStage2D, uid: String) -> bool:
	var foe := on.figure(uid)
	if foe == null or not foe.visible:
		return false
	var body := foe.get_node_or_null("Peint") as Sprite3D
	return body != null and body.modulate.a > 0.01


## La personne, peinte de profil tournée vers les ennemis, derrière le dernier allié.
func _bring(who: String) -> Node3D:
	var young := CharacterAge.figure_of(who)
	var height := CharacterAge.height_of(who, Figure2D.height_m(young)) * Figure2D.combat_scale(young)
	var back := 0.0
	for body: Sprite3D in stage.painted_bodies():
		back = minf(back, (body.get_parent() as Node3D).position.x)
	var limit := -(stage.view_half_width() - EDGE)
	var at := Vector3(maxf(limit, back - BEHIND), 0.0, 0.25)
	if at.x > back - BEHIND * 0.6:
		at.z = 0.9  # pas de place derrière : un pas devant, pour rester visible
	var root := Node3D.new()
	root.name = "Source"
	root.set_meta("taille", height)
	var body := BattleStage2D.painted(young, height, BattleStage2D.ROW_ALLY)
	body.modulate = Color(stage.light, 0.0)
	root.add_child(body)
	add_child(root)
	root.position = at
	create_tween().tween_property(body, "modulate:a", 1.0, ARRIVE / stage.speed)
	return root


## Ses mains, devant elle, à mi-corps.
func hands() -> Vector3:
	var height := float(source.get_meta("taille", 1.3))
	return source.position + Vector3(height * 0.22, height * 0.56, 0.05)


## Le buste d'une cible.
func struck_point(target: Combatant) -> Vector3:
	var foe := stage.figure(target.uid)
	return foe.position + Vector3.UP * float(foe.get_meta("taille", 1.7)) * 0.6


func _run(sound: String) -> void:
	await _wait(ARRIVE)
	var spark := _halo(hands(), 0.15, GLOW)
	var grow := create_tween()
	grow.tween_property(spark, "scale", Vector3.ONE * 4.0, CHARGE / stage.speed).set_ease(Tween.EASE_IN)
	await _wait(CHARGE)
	if not is_inside_tree():
		return
	if not sound.is_empty():
		Audio.play_sound(sound)
	_strike(spark)
	var from := source.position
	var recoil := create_tween()
	recoil.tween_property(source, "position", from + Vector3(-0.22, 0.12, 0.0), 0.1 / stage.speed)
	recoil.tween_property(source, "position", from + Vector3(-0.22, 0.0, 0.0), 0.16 / stage.speed)


func _strike(spark: Sprite3D) -> void:
	var from := hands()
	var ends: Array[Vector3] = []
	var halos: Array[Sprite3D] = [spark]
	var arcs := MeshInstance3D.new()
	arcs.name = "Arcs"
	var mesh := ImmediateMesh.new()
	arcs.mesh = mesh
	arcs.material_override = _ink()
	add_child(arcs)
	if not stage.reduced_motion:
		stage.fx.screen_flash(Color(GLOW, 1.0), 0.35)
		stage.shake(0.12)
	for target in targets:
		var foe := stage.figure(target.uid)
		var height := float(foe.get_meta("taille", 1.7))
		ends.append(struck_point(target))
		halos.append(_halo(ends[-1], 4.5, GLOW))
		stage.flare(target.uid)
		stage.fx.spawn("eclat_lourd", foe.position, Color(GLOW, 1.0), height)
		stage.fx.spawn("etincelles", foe.position, CORE, height)
		ParalysisArcs2D.attach(stage, target)
	var spent := 0.0
	while spent < STRIKE and is_inside_tree():
		mesh.clear_surfaces()
		for to in ends:
			_draw(mesh, from, to, 0.05, 0.26, RISE)
			_draw(mesh, from, to, 0.016, 0.4, RISE)
			for i in 2:
				var k := _rng.randf_range(0.25, 0.7)
				var start := from.lerp(to, k) + Vector3.UP * RISE * sin(PI * k)
				_draw(mesh, start, start + Vector3(_rng.randf_range(0.2, 0.6), _rng.randf_range(-0.7, 0.7), 0.0),
					0.018, 0.12)
		spent += FLICKER
		await _wait(FLICKER)
	if not is_inside_tree():
		return
	arcs.queue_free()
	var fade := create_tween().set_parallel()
	for halo in halos:
		fade.tween_property(halo, "modulate:a", 0.0, SETTLE / stage.speed)
		fade.tween_callback(halo.queue_free).set_delay(SETTLE / stage.speed)


## Un zigzag : un large halo bleu et un cœur blanc par-dessus.
func _draw(mesh: ImmediateMesh, a: Vector3, b: Vector3, width: float, amplitude: float,
		rise: float = 0.0) -> void:
	var points: Array[Vector3] = [a]
	var steps := 14
	for i in range(1, steps):
		var k := float(i) / steps
		var side := (1.0 if i % 2 == 0 else -1.0) * _rng.randf_range(0.3, 1.0) * amplitude * sin(PI * k)
		points.append(a.lerp(b, k) + Vector3(0.0, side + rise * sin(PI * k), 0.0))
	points.append(b)
	ribbon(mesh, points, width * 4.0, Color(GLOW, 0.4))
	ribbon(mesh, points, width, CORE)


## Ruban plat face à la caméra fixe le long de [param points], ajouté à [param mesh].
static func ribbon(mesh: ImmediateMesh, points: Array[Vector3], width: float, color: Color) -> void:
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in points.size():
		var along := points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
		var side := Vector3(-along.y, along.x, 0.0).normalized() * width * 0.5
		mesh.surface_set_color(color)
		mesh.surface_add_vertex(points[i] + side)
		mesh.surface_set_color(color)
		mesh.surface_add_vertex(points[i] - side)
	mesh.surface_end()


## Encre des arcs : couleurs franches, devant les corps, sans lumière.
static func _ink() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.render_priority = 2
	return mat


func _halo(at: Vector3, size: float, color: Color) -> Sprite3D:
	var halo := Sprite3D.new()
	halo.texture = HALO
	halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	halo.shaded = false
	halo.no_depth_test = true
	halo.render_priority = 1
	halo.modulate = color
	halo.pixel_size = size * 0.25 / HALO.get_width()
	halo.position = at
	add_child(halo)
	return halo


func _wait(seconds: float) -> void:
	if is_inside_tree():
		await get_tree().create_timer(seconds / stage.speed, false).timeout
