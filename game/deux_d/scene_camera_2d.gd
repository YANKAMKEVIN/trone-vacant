class_name SceneCamera2D
extends Node
## La caméra des scènes du jeu 2D : pendant un dialogue elle cadre ceux qui se parlent, au-dessus
## du panneau, se rapproche de qui garde la parole et serre les moments forts (les humeurs fortes de
## la mise en scène 3D) ; à la fin elle revient en douceur à l'exploration. Elle ne montre jamais
## le bord de la peinture. « Mouvements réduits » : recadrage immédiat, sans zoom.

## Agrandissement de chaque plan [D] : plus serré, la peinture deviendrait floue.
const PUSH: Dictionary = {"marche": 1.0, "large": 1.07, "rapproche": 1.15, "fort": 1.24}
## Vitesse du recadrage (par seconde) [D].
const EASE: float = 2.6
## Part de la hauteur vue dont les visages montent au-dessus du centre (le panneau est en bas) [D].
const LIFT: float = 0.17
## Écart le plus grand (part de la largeur vue) où les deux tiennent dans le même plan [D].
const TOGETHER: float = 0.62
## Recul le plus grand pour montrer les deux [D] : au-delà, les corps sont trop petits.
const WIDE_MIN: float = 0.7
## Haut et bas (part de la hauteur vue) du cadre libre, entre la bande de cinéma et le panneau [D].
const TOP: float = 0.02
const FREE: float = 0.71
## L'ombre reste ce temps après la dernière réplique (s) [D].
const QUIET: float = 0.35
## Part de la hauteur vue que la caméra peut prendre sous la carte, cachée par l'ombre [D].
const UNDER: float = 0.22
## Opacité de l'ombre quand la caméra reste sur la peinture [D].
const LIGHT_SHADE: float = 0.45
## L'ombre tombe et s'efface (par seconde) [D].
const SHADE_SPEED: float = 2.2
## Arrivée dans un lieu : la caméra recule de ce rapprochement jusqu'au plan de marche [D].
const ARRIVAL_PUSH: float = 1.1

var place: Place2D
var shot: String = "marche"
var focus: Vector2 = Vector2.ZERO
var push: float = 1.0
var base_zoom: float = 1.0
## Ombre du bas de l'écran pendant une scène (0 à 1) : le panneau se lit mieux, et la caméra peut
## descendre sous la peinture sans que le bord se voie.
var shade: float = 0.0
var _shade_rect: TextureRect
## Plan sur celui qui parle au loin : le héros passe sous le panneau, l'ombre pleine le cache.
var _alone: bool = false
## Recul du plan quand ceux qui se parlent sont loin l'un de l'autre (1 : aucun).
var _wide: float = 1.0
## Plan des deux ensemble : [member focus] est le milieu de leurs corps, centré au-dessus du panneau.
var _both: bool = false
## Temps depuis que le panneau est fermé : l'ombre attend un peu entre deux répliques.
var _quiet: float = 0.0
var _layer: CanvasLayer
var _last: String = ""
var _rules: DialogueCut = DialogueCut.new()


static func attach(target: Place2D) -> SceneCamera2D:
	var node := SceneCamera2D.new()
	node.name = "CameraScene"
	node.place = target
	node.base_zoom = target.camera.zoom.x
	target.add_child(node)
	node._build_shade()
	target.story.scene_started.connect(func(_id: String) -> void: node._last = "")
	target.story.line_presented.connect(node.frame_line)
	target.story.scene_finished.connect(func(_id: String) -> void: node.release())
	return node


func release() -> void:
	shot = "marche"
	_last = ""


## Entrée dans le lieu : on part d'un plan un peu serré qui s'ouvre.
func arrive() -> void:
	if shot != "marche":
		# Une scène commence aussitôt : son cadre est déjà le bon quand l'image s'ouvre.
		push = _goal()
		shade = 1.0
		_apply_zoom()
		place.camera.position = place.camera_target()
		return
	if not _calm():
		push = ARRIVAL_PUSH
		_apply_zoom()


## Cadre la réplique ou le choix [param step].
func frame_line(step: Dictionary) -> void:
	var hero := place.hero.position
	var who := str(step.get("dit", ""))
	var speaker := body_of(who)
	var view := place.get_viewport_rect().size / base_zoom
	_alone = false
	_wide = 1.0
	_both = false
	_quiet = 0.0
	if speaker == null:
		focus = hero
		shot = "large"
	else:
		var at := speaker.position if speaker.get_parent() != place.hero else hero
		var apart := absf(at.x - hero.x) > view.x * TOGETHER or absf(at.y - hero.y) > view.y * 0.4
		var strong: bool = _rules.is_strong(DialogueCut.mood_of(step))
		shot = "fort" if strong else ("large" if _last.is_empty() else "rapproche")
		if apart:
			# Les deux d'abord : la caméra recule, si la peinture couvre encore l'écran.
			var body := place.hero.figure.height_px
			var top := minf(at.y - speaker.height_px, hero.y - body)
			var bottom := maxf(at.y, hero.y)
			var wide := minf(view.x * 0.86 / (absf(at.x - hero.x) + body), view.y * (FREE - TOP) / (bottom - top))
			if wide >= maxf(WIDE_MIN, _cover()):
				focus = Vector2((at.x + hero.x) / 2.0, (top + bottom) / 2.0)
				_wide = minf(1.0, wide)
				_both = true
				shot = "large"
				apart = false
		_alone = apart
		if not _both:
			focus = at if apart else hero.lerp(at, 0.5 if shot == "large" else 0.68)
	_last = who if not who.is_empty() else _last


## Corps montré de [param who] le plus proche du héros (null : une voix, un absent).
func body_of(who: String) -> Figure2D:
	if who.is_empty():
		return null
	var voices: Dictionary = Figure2D.data().get("voix", {})  # un garde parle pour les siens
	var figure := CharacterAge.figure_of(str(voices.get(who, who)), place.state.flags)
	var best: Figure2D = null
	for body: Figure2D in place.get_tree().get_nodes_in_group(Figure2D.GROUP):
		if body.who != figure or not body.is_visible_in_tree() or not place.is_ancestor_of(body):
			continue
		if best == null or _gap(body) < _gap(best):
			best = body
	return best


func _gap(body: Figure2D) -> float:
	return body.global_position.distance_squared_to(place.hero.global_position)


## Appelé par le lieu à chaque image, avant de placer la caméra.
func step(delta: float) -> void:
	_quiet = 0.0 if place.story.panel.visible else _quiet + delta
	var goal := _goal()
	push = lerpf(push, goal, minf(1.0, EASE * delta))
	shade = move_toward(shade, 0.0 if shot == "marche" or _quiet > QUIET else 1.0, SHADE_SPEED * delta)
	var view_h := place.get_viewport_rect().size.y / place.camera.zoom.y
	var beyond := place.camera.position.y + view_h / 2.0 - place.layout.frame.end.y
	_shade_rect.modulate.a = shade * lerpf(LIGHT_SHADE, 1.0, 1.0 if _alone else smoothstep(-0.04, 0.0, beyond / view_h))
	_apply_zoom()


## Centre voulu dans la scène ; [param view] : morceau de carte vu.
func center(view: Vector2) -> Vector2:
	if shot == "marche":
		return place.hero.position
	if _both:
		return focus + Vector2(0.0, view.y * (1.0 - FREE - TOP) / 2.0)
	# Seul à l'image : un peu plus haut, pour que le héros reste tout entier sous le panneau.
	return focus + Vector2(0.0, view.y * (LIFT * 0.45 if _alone else LIFT) - place.hero.figure.height_px * 0.5)


## Ce que la caméra peut montrer sous la carte (px de la carte) pour une vue haute de [param view_h].
func under(view_h: float) -> float:
	return smoothstep(0.5, 1.0, shade) * UNDER * view_h


## Plus bas que cela, le centre de la caméra montrerait le bord de la carte sous l'ombre.
func lowest() -> float:
	var view_h := place.get_viewport_rect().size.y / place.camera.zoom.y
	if place.layout.frame.size.y <= view_h:
		return INF
	return place.layout.frame.end.y + under(view_h) - view_h / 2.0


func _build_shade() -> void:
	var dark := Gradient.new()
	dark.offsets = PackedFloat32Array([0.0, 0.42, 0.66, 1.0])
	dark.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.55), Color(0, 0, 0, 1), Color(0, 0, 0, 1)])
	var texture := GradientTexture2D.new()
	texture.gradient = dark
	texture.fill_from = Vector2.ZERO
	texture.fill_to = Vector2(0, 1)
	texture.width = 4
	texture.height = 256
	_layer = CanvasLayer.new()
	_layer.name = "OmbreScene"
	_layer.layer = 1  # sous le récit et son panneau (couche 5)
	add_child(_layer)
	_shade_rect = TextureRect.new()
	_shade_rect.texture = texture
	_shade_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade_rect.anchor_top = 1.0 - UNDER * 3.0
	_shade_rect.modulate.a = 0.0
	_layer.add_child(_shade_rect)


func _apply_zoom() -> void:
	var z := base_zoom * maxf(minf(1.0, _cover()), push)
	place.camera.zoom = Vector2(z, z)


func _goal() -> float:
	if _both:
		return _wide
	return 1.0 if _calm() else float(PUSH[shot])


## Plus petit recul où la peinture couvre encore tout l'écran.
func _cover() -> float:
	var view := place.get_viewport_rect().size / base_zoom
	return maxf(view.x / place.layout.frame.size.x, view.y / place.layout.frame.size.y)


## Un combat ouvert par la scène a son propre écran : pas d'ombre de dialogue dessus (vu le 14/12).
func _process(_delta: float) -> void:
	var field := place.get_node_or_null("Rencontres")
	var fighting: bool = field != null and is_instance_valid(field.get("battle_scene"))
	_layer.visible = not fighting
	if fighting:
		shade = 0.0
		_shade_rect.modulate.a = 0.0


func _calm() -> bool:
	return Settings.values.switch("mouvements_reduits")
