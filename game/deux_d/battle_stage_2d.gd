class_name BattleStage2D
extends BattleStage
## Le combat du jeu 2D : la logique et l'interface du combat 3D ([BattleScene]), joués par des
## personnages peints debout (planches de `data/deux_d/figures.json`, vue de profil) devant le
## lieu peint lui-même, assombri. La caméra est fixe, de côté (les alliés à gauche, les ennemis
## à droite) : le décor peint ne bouge pas, seuls les corps bondissent, frappent et tombent.
## Sans planche : silhouette neutre (règle 10, validation technique seulement).

## Plan fixe du combat [D] : caméra de côté, un peu au-dessus, vers le centre du terrain.
const CAMERA_AT: Vector3 = Vector3(0.0, 3.0, 6.0)
const CAMERA_LOOK: Vector3 = Vector3(0.0, 0.8, 0.0)
const CAMERA_FOV: float = 42.0
## Ombre au sol sous chaque corps (m) [D].
const SHADOW_SIZE: Vector2 = Vector2(1.0, 0.42)
## Rangée de la planche selon le camp : les alliés regardent à droite, les ennemis à gauche.
const ROW_ALLY: String = "droite"
const ROW_ENEMY: String = "gauche"
## Formation vue de côté [D] : part de la profondeur gardée, et écart de côté par mètre de profondeur.
const DEPTH_KEPT: float = 0.35
const DEPTH_TO_SIDE: float = 0.6
## Les actions se posent au centre, entre les combattants [D] (à droite elles cachaient l'ennemi).
var actions_anchor: float = 0.5
## Place gardée entre un corps et le bord de l'écran (m) : sa largeur et la plaque de son nom [D].
const EDGE: float = 0.85
## Les boutons PARADE / ESQUIVE (bas à droite) couvrent le bord droit : le rang de droite reste à gauche d'eux,
## en part de la demi-largeur du terrain (QA 2D du 16/12 : l'ennemi du fond disparaissait derrière PARADE) [D].
const UI_RIGHT_SHARE: float = 0.7
## Écart voulu entre deux corps d'un rang resserré, et place la plus avancée du premier (m) [D].
const BODY_GAP: float = 0.95
const FRONT_MIN: float = 1.1
## Durée de l'effacement d'un corps vaincu (s, ×1) [D].
const FALL_SECONDS: float = 0.6
## Durée du grand pas (image « grand_pas » de la planche) à ×1 [D].
const STRIDE_SECONDS: float = 0.35

## Ombre portée par la lumière du lieu peint [D] : direction au sol (x vers la droite de l'écran,
## y vers le spectateur), longueur en part de la taille, opacité. Un lieu la règle par
## « ombre_combat » ; par défaut, le soleil des peintures vient d'en haut à droite.
const CAST_SHADOW: Dictionary = {"vers": [-0.6, 0.8], "longueur": 0.6, "opacite": 0.5}

## Lumière du lieu sur les corps peints (teinte du moment, voile du combat) : les corps prennent
## la couleur du décor au lieu de briller par-dessus.
var light: Color = Color.WHITE
## Ombre portée du lieu (clés de [constant CAST_SHADOW]).
var cast_shadow: Dictionary = CAST_SHADOW
## Plan de la caméra : celui du fond de combat peint du lieu (`fond_combat` : « camera »,
## « regard », « champ »), sinon le plan fixe par défaut au-dessus de la carte.
var camera_at: Vector3 = CAMERA_AT
var camera_look: Vector3 = CAMERA_LOOK
var camera_fov: float = CAMERA_FOV
## Décalage de côté de toute la formation (m, « decalage » du fond) : garde les corps sur le sol
## dégagé de la peinture (hors d'un bassin, d'un pilier).
var shift_x: float = 0.0
## Luminosité moyenne attendue du fond (0..1, -1 inconnue) : un fond sombre est relevé ([Exposure2D]).
var scene_mean: float = -1.0


## Prend le plan de caméra d'un fond de combat peint ([param backdrop], vide : plan par défaut).
func frame_for(backdrop: Dictionary) -> void:
	camera_at = _vec3(backdrop.get("camera"), CAMERA_AT)
	camera_look = _vec3(backdrop.get("regard"), CAMERA_LOOK)
	camera_fov = float(backdrop.get("champ", CAMERA_FOV))
	shift_x = float(backdrop.get("decalage", 0.0))


static func _vec3(raw: Variant, fallback: Vector3) -> Vector3:
	if raw is Array and (raw as Array).size() == 3:
		return Vector3(float(raw[0]), float(raw[1]), float(raw[2]))
	return fallback

static var _silhouette: Texture2D
static var _shadow: Texture2D


## Corps peint : une image de la planche, toujours tournée vers la caméra, pieds au sol.
func _make_figure(c: Combatant, profile: Dictionary) -> Node3D:
	var young := String(profile.get("figure", c.base_id))
	var who := CharacterAge.figure_of(young)  # adulte après son saut de sept ans, comme en exploration
	var height := CharacterAge.height_of(young, float(profile.get("taille", Figure2D.height_m(who))))
	if bool(profile.get("immobile", false)):
		height = Figure2D.height_m(who)  # un objet (poteau, mannequin) : la peinture fixe sa taille
	height *= Figure2D.combat_scale(who)
	var root := Node3D.new()
	root.name = c.uid.replace("#", "_")
	root.set_meta("taille", height)
	root.add_child(_shadow_mesh())
	var row := ROW_ALLY if c.is_ally() else ROW_ENEMY
	var body := painted(who, height, row)
	var poses := CombatPoses2D.sheet(who, c.weapon)
	if not poses.is_empty():
		_wear(body, poses, row, height)
	body.position.y = Figure2D.flight_m(who)  # une bête volante plane au-dessus de son ombre
	root.add_child(body)
	return root


## Habille [param body] de sa planche de combat [param poses] (arme en main), à sa taille réelle :
## le corps debout (geste de victoire) occupe « part_corps » de la hauteur d'une image [D 0,8].
static func _wear(body: Sprite3D, poses: Dictionary, row: String, height: float) -> void:
	CombatPoses2D.wear(body, poses, row)
	var frame_h := body.texture.get_size().y / float(body.vframes)
	body.pixel_size = height / (frame_h * float(poses.get("part_corps", 0.8)))
	body.offset = Vector2(0.0, frame_h / 2.0 - Figure2D.foot_gap(body.texture, body.vframes))
	body.set_meta("taille", height)
	var shade := body.get_parent().get_node_or_null("OmbrePortee") as Sprite3D if body.get_parent() else null
	if shade != null:
		shade.pixel_size = body.pixel_size
		shade.offset = body.offset


## Image de [param who] haute de [param height] m, de la rangée [param row] de sa planche.
static func painted(who: String, height: float, row: String) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.name = "Peint"
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	if Figure2D.has_art(who):
		sprite.texture = load(str(Figure2D.entry(who).planche)) as Texture2D
		sprite.set_meta("figure", who)
		sprite.hframes = Figure2D.columns(who)
		sprite.vframes = 4
		sprite.frame = int(Figure2D.ROWS.get(row, 0)) * sprite.hframes + Figure2D.rest_column(who, row)
	else:
		sprite.texture = silhouette()
	var frame_h := sprite.texture.get_size().y / float(sprite.vframes)
	sprite.pixel_size = height / frame_h
	sprite.offset = Vector2(0.0, frame_h / 2.0 - Figure2D.foot_gap(sprite.texture, sprite.vframes))
	return sprite


## Silhouette neutre (sans planche) : un volume sombre, sans faux dessin.
static func silhouette() -> Texture2D:
	if _silhouette == null:
		var img := Image.create(48, 160, false, Image.FORMAT_RGBA8)
		for y in 160:
			for x in 48:
				var head := Vector2(x - 24, y - 20).length() < 15.0
				var body := y > 34 and absf(x - 24) < 16.0 - maxf(0.0, (y - 140) * 0.2)
				if head or body:
					img.set_pixel(x, y, Color("3a4a7a") if body else Color("4a5a8a"))
		_silhouette = ImageTexture.create_from_image(img)
	return _silhouette


func _shadow_mesh() -> MeshInstance3D:
	if _shadow == null:
		var gradient := Gradient.new()
		gradient.set_color(0, Color(0, 0, 0, 0.55))
		gradient.set_color(1, Color(0, 0, 0, 0.0))
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		_shadow = tex
	var quad := QuadMesh.new()
	quad.size = SHADOW_SIZE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = _shadow
	var mesh := MeshInstance3D.new()
	mesh.name = "Ombre"
	mesh.mesh = quad
	mesh.material_override = mat
	mesh.rotation_degrees = Vector3(-90, 0, 0)
	mesh.position.y = 0.01
	return mesh


## Le décor est le lieu peint (le canevas 2D, dessiné en fond), sans lumière 3D.
func _environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CANVAS
	e.background_canvas_max_layer = 0
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	Exposure2D.apply(self, scene_mean, e)
	env.environment = e
	add_child(env)


func build(battle: Battle, own_world: bool = true) -> void:
	super.build(battle, own_world)
	for uid: String in _figures:
		_spread(uid)
	_keep_in_view()
	RankSpacing2D.unpile(_figures, _home, _rings, side_limit(1.0), FRONT_MIN, side_limit(-1.0))
	for uid: String in _figures:
		var root: Node3D = _figures[uid]
		var body := root.get_node_or_null("Peint") as Sprite3D
		if body == null:
			continue
		body.modulate = light
		root.add_child(cast_from(body, root.rotation.y))
	BattleBreath2D.attach(self)


## Vu de côté, la formation en profondeur du 3D cache les corps l'un derrière l'autre : la
## profondeur est tassée et rendue en écart de côté [D], chaque corps garde sa place au sol.
func _spread(uid: String) -> void:
	var f: Node3D = _figures[uid]
	var p := f.position
	var side := -1.0 if p.x < 0.0 else 1.0
	var spread := Vector3(p.x + side * (1.2 - p.z) * DEPTH_TO_SIDE + shift_x, 0.0, p.z * DEPTH_KEPT)
	f.position = spread
	_home[uid] = f.transform
	if _rings.has(uid):
		(_rings[uid] as Node3D).position = spread + Vector3(0, 0.02, 0)


## Demi-largeur du terrain vue par la caméra fixe (m), au plan des corps (jeu en paysage : 16:9 au moins).
func view_half_width() -> float:
	var screen := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(16, 9)
	return camera_at.distance_to(camera_look) * tan(deg_to_rad(camera_fov) * 0.5) * maxf(screen.x / screen.y, 16.0 / 9.0)


## Borne des centres (m) du rang de [param side] (+1 : droite de l'écran, sous les boutons de défense).
func side_limit(side: float) -> float:
	var edge := view_half_width() - EDGE
	return minf(edge, view_half_width() * UI_RIGHT_SHARE) if side > 0.0 else edge


## Aucun corps coupé par le bord : un rang trop étalé est réparti entre le bord et le centre, dans
## le même ordre (défaut vu le 14/12 : le second éclaireur à moitié hors de l'écran).
func _keep_in_view() -> void:
	for side: float in [-1.0, 1.0]:
		var limit := side_limit(side)
		var rank: Array = _figures.keys().filter(func(uid: String) -> bool: return (_figures[uid] as Node3D).position.x * side > 0.0)
		rank.sort_custom(func(a: String, b: String) -> bool:
			return (_figures[a] as Node3D).position.x * side < (_figures[b] as Node3D).position.x * side)
		if rank.is_empty() or (_figures[rank[-1]] as Node3D).position.x * side <= limit:
			continue
		var near := (_figures[rank[0]] as Node3D).position.x * side
		near = maxf(FRONT_MIN, minf(near, limit - BODY_GAP * (rank.size() - 1)))
		for i in rank.size():
			var f: Node3D = _figures[rank[i]]
			f.position.x = side * lerpf(near, limit, float(i) / maxi(1, rank.size() - 1))
			_home[rank[i]] = f.transform
			if _rings.has(rank[i]):
				(_rings[rank[i]] as Node3D).position.x = f.position.x


## Ombre portée de [param body] : la même image, couchée au sol dans la direction de la lumière
## du lieu, qui suit chaque image de la planche. [param root_yaw] : rotation du corps (repère local).
func cast_from(body: Sprite3D, root_yaw: float) -> Sprite3D:
	var shade := Sprite3D.new()
	shade.name = "OmbrePortee"
	shade.texture = body.texture
	shade.hframes = body.hframes
	shade.vframes = body.vframes
	shade.frame = body.frame
	shade.pixel_size = body.pixel_size
	shade.offset = body.offset
	shade.shaded = false
	shade.no_depth_test = false
	shade.texture_filter = body.texture_filter
	shade.modulate = Color(0.05, 0.03, 0.06, float(cast_shadow.get("opacite", 0.5)))
	var to: Array = cast_shadow.get("vers", [-0.6, 0.8])
	var dir := Vector2(float(to[0]), float(to[1])).normalized()
	# Couchée en biais, pas tournée : la ligne des pieds reste dans le plan du corps (axe x de
	# l'écran), chaque pied garde son ombre sous lui ; le haut de l'image file vers [dir].
	var along := Vector3(dir.x, 0.0, dir.y) * float(cast_shadow.get("longueur", 0.6))
	shade.basis = Basis(Vector3.UP, root_yaw).inverse() * Basis(Vector3.RIGHT, along, Vector3.DOWN)
	shade.position.y = 0.012
	body.frame_changed.connect(func() -> void: shade.frame = body.frame)
	body.texture_changed.connect(func() -> void:
		shade.texture = body.texture
		shade.hframes = body.hframes
		shade.vframes = body.vframes
		shade.pixel_size = body.pixel_size
		shade.offset = body.offset)
	return shade


func base_frame(_battle: Battle) -> Transform3D:
	return Transform3D(Basis(), camera_at).looking_at(camera_look, Vector3.UP)


func turn_frame(_uid: String, battle: Battle) -> Transform3D:
	return base_frame(battle)


func camera_spec() -> Dictionary:
	var spec := super.camera_spec()
	spec["champ"] = camera_fov
	return spec


## Gestes de la planche de combat lorsqu’elle existe ; sinon grand pas de la marche.
## Rend le marqueur de la pose jouée, ou -1 pour conserver les temps communs sans planche.
func play_clip(uid: String, usage: String) -> float:
	var factor := float(BattleMotions.recipe(usage).get("duree", 1.0))
	var weapon := CombatPoses2D.weapon_of(usage)
	usage = BattleMotions.legacy(usage)
	var sprite := _sprite(uid)
	if sprite != null and sprite.has_meta("planche_combat"):
		_swap_weapon(sprite, weapon)
		return CombatPoses2D.play(sprite, usage, speed / factor) * factor
	if sprite == null or sprite.hframes < 4:
		return -1.0
	var who := str(sprite.get_meta("figure", ""))
	var cols := sprite.hframes
	var row := sprite.frame / cols
	var rest := row * cols + Figure2D.rest_column(who, str(Figure2D.ROWS.find_key(row)))
	if usage == "victoire":
		sprite.frame = int(Figure2D.ROWS["bas"]) * cols + Figure2D.rest_column(who, "bas")
	elif usage.begins_with("frappe") or usage == "tir" or usage == "incantation":
		sprite.frame = row * cols + Figure2D.stride_column(who)
		get_tree().create_timer(STRIDE_SECONDS / speed).timeout.connect(sprite.set.bind("frame", rest))
	return -1.0


func clip_impact(uid: String, usage: String) -> float:
	var factor := float(BattleMotions.recipe(usage).get("duree", 1.0))
	usage = BattleMotions.legacy(usage)
	var sprite := _sprite(uid)
	return CombatPoses2D.impact_of(usage) * factor if sprite != null \
		and sprite.has_meta("planche_combat") else -1.0


## Un ennemi vaincu ne s'écrase pas en tas : peint, il s'efface en glissant un peu au sol [D].
func play_fall(uid: String) -> void:
	var f := figure(uid)
	var sprite := _sprite(uid)
	if f == null or sprite == null:
		super.play_fall(uid)
		return
	CombatPoses2D.play(sprite, "chute", speed)
	var tw := create_tween().set_parallel(true)
	for s: Sprite3D in [sprite, f.get_node_or_null("OmbrePortee") as Sprite3D]:
		if s != null:
			tw.tween_property(s, "modulate:a", 0.0, FALL_SECONDS / speed)
	tw.tween_property(f, "position:y", -0.08, FALL_SECONDS / speed)


func play_rise(uid: String) -> void:
	var f := figure(uid)
	var sprite := _sprite(uid)
	if f == null or sprite == null:
		super.play_rise(uid)
		return
	f.visible = true
	f.position.y = 0.0
	sprite.modulate.a = 1.0
	var shade := f.get_node_or_null("OmbrePortee") as Sprite3D
	if shade != null:
		shade.modulate.a = float(cast_shadow.get("opacite", 0.5))
	CombatPoses2D.show(sprite, "garde")


## Une frappe à une autre arme (changement d'arme en combat) : la planche de cette arme, aussitôt.
func _swap_weapon(sprite: Sprite3D, weapon: String) -> void:
	if weapon.is_empty():
		return
	var poses := CombatPoses2D.sheet(str(sprite.get_meta("figure", "")), weapon)
	if not poses.is_empty() and poses != sprite.get_meta("planche_combat"):
		_wear(sprite, poses, str(sprite.get_meta("rangee_combat", ROW_ALLY)), float(sprite.get_meta("taille", 1.6)))


func _new_fx() -> BattleFx:
	return BattleFx2D.new()


## Vrai si la planche de combat de [param uid] a sa propre flamme peinte (« flamme » : la torche).
func has_flame(uid: String) -> bool:
	var sprite := _sprite(uid)
	return sprite != null and CombatPoses2D.flame_of(sprite).x >= 0.0


## Flamme peinte de [param uid] dans le geste montré, dans le repère du terrain : les projectiles
## de feu partent de la torche, pas du torse.
func flame_point(uid: String) -> Vector3:
	var sprite := _sprite(uid)
	var at := CombatPoses2D.flame_of(sprite)
	var frame := sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes)
	var px := Vector2((at.x - 0.5) * frame.x, sprite.offset.y + (0.5 - at.y) * frame.y) * sprite.pixel_size
	return figure(uid).position + camera.basis.x * px.x + camera.basis.y * px.y


## Corps peints présents sur le terrain (souffle : [BattleBreath2D]).
func painted_bodies() -> Array:
	return _figures.keys().map(_sprite).filter(func(s: Sprite3D) -> bool: return s != null)


func _sprite(uid: String) -> Sprite3D:
	var f := figure(uid)
	return f.get_node_or_null("Peint") as Sprite3D if f != null else null


## Éclat BRAISE sur l'image peinte.
func _flash(f: Node3D, seconds: float) -> void:
	var sprite := f.get_node_or_null("Peint") as Sprite3D
	if sprite == null:
		return
	sprite.modulate = UiTokens.color("BRAISE").lerp(light, 0.35)
	get_tree().create_timer(seconds / speed).timeout.connect(sprite.set.bind("modulate", light))


## La secousse emporte aussi le fond peint.
func shake(strength: float) -> void:
	get_tree().call_group(BattleEcho2D.GROUP, "follow", camera)
	super(strength)
