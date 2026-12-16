class_name BattleFx2D
extends BattleFx
## Effets du combat 2D : les mêmes que le 3D, accordés à la peinture. Le fond est le lieu peint,
## sans lueur d'écran : une bille additive y devenait un disque jaune uni, et des flammes additives
## une tache blanche. Les projectiles sont donc des images peintes, et le feu garde ses couleurs.

## Image d'un projectile (data/battle/effets_peints.json, « particules ») et sa taille (× rayon).
const SHOTS: Dictionary = {
	"boule_de_feu": {"image": "flammes_main", "taille": 5.0, "couleur": "ffffff"},
	"goutte": {"image": "eclaboussure", "taille": 4.0},
	"esprit": {"image": "motes", "taille": 3.0},
	"fauve": {"image": "motes", "taille": 3.0},
}
## Le feu au sol reste sous les pieds : le terrain peint n'a pas de profondeur [D].
const GROUND_DEPTH: float = 0.12
const GROUND_LIFT: float = 0.22
## Part des particules gardée devant la peinture : les gerbes du 3D cachaient les corps [D].
const DENSITY: float = 0.55

## Flamme déjà en couleurs (tools/assets/flamme_2d.gd).
const FLAME: Texture2D = preload("res://assets/fx/flamme_2d.webp")
## La traînée d'une boule de feu : de petites flammèches brèves. En taille réelle, la première
## dessinait une seconde flamme à côté de la torche.
const TRAIL_SIZE: float = 0.4
const TRAIL_LIFE: float = 0.22

## Poussière et brume : leur teinte, assombrie pour rester dans la lumière du fond [D].
const DUST_SHADE: float = 0.72

static var _dust_mats: Dictionary = {}
static var _fire_mat: StandardMaterial3D
static var _fade: Gradient


## Le coup touche aussi le décor peint ([BattleEcho2D]).
func spawn(kind: String, at: Vector3, color: Color, height: float = 1.6,
		toward: Vector3 = Vector3.ZERO, strength: float = 1.0) -> void:
	super(kind, at, color, height, toward, strength)
	if camera == null or not camera.is_inside_tree():
		return
	var screen := camera.get_viewport().get_visible_rect().size
	var point := camera.unproject_position(to_global(at + Vector3.UP * height * 0.4))
	get_tree().call_group(BattleEcho2D.GROUP, "strike", kind, point / screen, color, strength, reduced_motion)


func _orb(kind: String, size: float, color: Color) -> MeshInstance3D:
	if kind in ["fleche", "harpon", "pierre"]:
		return super(kind, size, color)
	var shot: Dictionary = SHOTS.get(kind, {"image": "motes", "taille": 3.0})
	var texture := FLAME if kind == "boule_de_feu" else FxPainted.texture("particules", str(shot.image))
	if texture == null:
		return super(kind, size, color)
	var orb := MeshInstance3D.new()
	orb.name = "Projectile"
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size * float(shot.taille)
	orb.mesh = quad
	var mat := painted(texture)
	mat.albedo_color = Color(str(shot.couleur)) if shot.has("couleur") else color
	orb.material_override = mat
	orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return orb


## Le terrain 2D n'a aucune lumière : la pierre de fronde sortait en disque noir, la flèche et le
## harpon en traits noirs. Leurs matières gardent leur couleur, sans éclairage.
func _finish_orb(orb: MeshInstance3D) -> void:
	var mat := orb.material_override as StandardMaterial3D
	if mat != null:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return
	for i in orb.mesh.get_surface_count():
		var surface := orb.mesh.surface_get_material(i) as StandardMaterial3D
		if surface == null:
			continue
		var plain := surface.duplicate() as StandardMaterial3D  # le maillage est partagé avec le 3D
		plain.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		orb.set_surface_override_material(i, plain)


## Matériau d'une image peinte posée devant le décor : ses couleurs, pas une addition de lumière.
static func painted(texture: Texture2D) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_texture = texture
	return mat


func _burst(kind: String, at: Vector3, color: Color, continuous: bool = false) -> CPUParticles3D:
	var fire := bool((FxParticles.BURSTS[kind] as Dictionary).get("feu", false))
	var p := super(kind, at + Vector3.UP * GROUND_LIFT if kind == "flammes" and not continuous else at,
		color, continuous)
	p.amount = maxi(3, roundi(p.amount * DENSITY))
	if bool((FxParticles.BURSTS[kind] as Dictionary).get("terne", false)):
		_paint_dust(p, kind)
	if not fire:
		return p
	if kind == "flammes" and not continuous:
		p.scale = Vector3(1.0, 1.0, GROUND_DEPTH)
	if _fire_mat == null:
		_fire_mat = painted(FLAME)
		_fire_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_fire_mat.billboard_keep_scale = true
		_fire_mat.vertex_color_use_as_albedo = true
		_fade = Gradient.new()
		_fade.set_color(0, Color.WHITE)
		_fade.set_color(1, Color(0.75, 0.3, 0.2, 0.0))
		_fade.add_point(0.55, Color(1.0, 0.9, 0.85, 0.95))
	var quad := p.mesh as QuadMesh
	quad.material = _fire_mat
	p.color_ramp = _fade
	if continuous:
		quad.size *= TRAIL_SIZE
		p.lifetime = TRAIL_LIFE
	return p


## La poussière d'un bond, additionnée, faisait une boule blanche sous les pattes du léopard.
func _paint_dust(p: CPUParticles3D, kind: String) -> void:
	var texture := FxPainted.texture("particules", kind)
	if texture == null:
		return
	if not _dust_mats.has(kind):
		var mat := painted(texture)
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.billboard_keep_scale = true
		mat.vertex_color_use_as_albedo = true
		_dust_mats[kind] = mat
	(p.mesh as QuadMesh).material = _dust_mats[kind]
	p.color = Color(p.color.darkened(1.0 - DUST_SHADE), p.color.a)
