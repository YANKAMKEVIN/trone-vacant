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
## Image du grand pas sur la planche (colonne « pas gauche ») et sa durée à ×1 [D].
const STRIDE_FRAME: int = 1
const STRIDE_SECONDS: float = 0.35

static var _silhouette: Texture2D
static var _shadow: Texture2D


## Corps peint : une image de la planche, toujours tournée vers la caméra, pieds au sol.
func _make_figure(c: Combatant, profile: Dictionary) -> Node3D:
	var who := String(profile.get("figure", c.base_id))
	var height := float(profile.get("taille", Figure2D.height_m(who)))
	var root := Node3D.new()
	root.name = c.uid.replace("#", "_")
	root.set_meta("taille", height)
	root.add_child(_shadow_mesh())
	root.add_child(painted(who, height, ROW_ALLY if c.is_ally() else ROW_ENEMY))
	return root


## Image de [param who] haute de [param height] m, de la rangée [param row] de sa planche.
static func painted(who: String, height: float, row: String) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.name = "Peint"
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.shaded = false
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	if Figure2D.has_art(who):
		sprite.texture = load(str(Figure2D.entry(who).planche)) as Texture2D
		sprite.hframes = 4
		sprite.vframes = 4
		sprite.frame = int(Figure2D.ROWS.get(row, 0)) * 4
	else:
		sprite.texture = silhouette()
	var frame_h := sprite.texture.get_size().y / float(sprite.vframes)
	sprite.pixel_size = height / frame_h
	sprite.offset = Vector2(0.0, frame_h / 2.0)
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
	env.environment = e
	add_child(env)


func base_frame(_battle: Battle) -> Transform3D:
	return Transform3D(Basis(), CAMERA_AT).looking_at(CAMERA_LOOK, Vector3.UP)


func turn_frame(_uid: String, battle: Battle) -> Transform3D:
	return base_frame(battle)


func camera_spec() -> Dictionary:
	var spec := super.camera_spec()
	spec["champ"] = CAMERA_FOV
	return spec


## Gestes peints : la planche n'a que la marche, alors une frappe montre le grand pas (image
## « pas gauche » du profil) le temps de l'élan, et la victoire tourne le corps vers la caméra.
## Rend -1 : le metteur en scène garde ses temps communs (élan, impact, retour).
func play_clip(uid: String, usage: String) -> float:
	var sprite := _sprite(uid)
	if sprite == null or sprite.hframes < 4:
		return -1.0
	var row := sprite.frame / 4
	if usage == "victoire":
		sprite.frame = int(Figure2D.ROWS["bas"]) * 4
	elif usage.begins_with("frappe") or usage == "tir" or usage == "incantation":
		sprite.frame = row * 4 + STRIDE_FRAME
		get_tree().create_timer(STRIDE_SECONDS / speed).timeout.connect(sprite.set.bind("frame", row * 4))
	return -1.0


func _sprite(uid: String) -> Sprite3D:
	var f := figure(uid)
	return f.get_node_or_null("Peint") as Sprite3D if f != null else null


## Éclat BRAISE sur l'image peinte.
func _flash(f: Node3D, seconds: float) -> void:
	for sprite: Sprite3D in f.find_children("*", "Sprite3D", true, false):
		sprite.modulate = UiTokens.color("BRAISE").lerp(Color.WHITE, 0.35)
		get_tree().create_timer(seconds / speed).timeout.connect(sprite.set.bind("modulate", Color.WHITE))
