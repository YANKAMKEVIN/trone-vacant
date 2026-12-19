class_name StealthField2D
extends Node2D
## Passage discret d'un lieu en 2D : la même logique que le jeu 3D ([Stealth], données de
## `data/recit/discretion/<lieu>.json`, en mètres du récit), mise en scène sur la carte peinte.
## Les gardes marchent (figures peintes, silhouette neutre sans planche), leur regard est un
## éventail BRAISE au sol, les cachettes offrent SE CACHER. Vu = repris au départ.
## Atteindre la sortie pose son drapeau, comme en 3D.

signal caught
signal escaped

## Opacité du regard tracé au sol [D] (plus franche qu'en 3D : le sol peint est chargé), et voilée.
const CONE_ALPHA: float = 0.44
const CONE_ALPHA_VEILED: float = 0.08
const CONE_STEPS: int = 14
const VEIL_FLAG: String = "deblocage.voie.voile"
## Teinte de Kamé caché : sombre et bleutée, à demi transparente [D].
const HIDDEN_TINT: Color = Color(0.38, 0.4, 0.58, 0.62)
## Sans s'être caché depuis ce temps (s), les cachettes s'allument au sol [D].
const HINT_AFTER: float = 20.0

var place: Place2D
var stealth: Stealth
var data: Dictionary = {}
var guards: Array[Figure2D] = []
var cones: Array[Polygon2D] = []
var hints: Array[Sprite2D] = []
var _searching: float = 0.0
## Le retour au départ passe sous le rideau d'encre (jamais sans écran : les tests et les bots
## sans fenêtre repartent d'un coup).
var with_curtain: bool = DisplayServer.get_name() != "headless"
var _returning: bool = false
## Déclencheur du bouton VOILE, recollé chaque image sous les pieds de Sika.
var _veil_trigger: Dictionary = {}


static func has_data(place_id: String) -> bool:
	return StealthField.has_data(place_id)


static func create(target: Place2D) -> StealthField2D:
	var field := StealthField2D.new()
	field.name = "Discretion"
	field.place = target
	field.data = placed(DataFile.load_dict(StealthField.DIR + target.layout.id + ".json"), target.layout)
	field.stealth = Stealth.from_data(field.data)
	return field


## Le passage replacé sur la peinture : `discretion` de la carte donne en px le départ, la
## sortie et les cachettes (`cachettes.<id>`), rendus en mètres du récit pour la logique.
static func placed(source: Dictionary, map: MapLayout2D) -> Dictionary:
	var out := source.duplicate(true)
	var change: Dictionary = map.data.get("discretion", {})
	if change.has("depart"):
		var at := map.to_m(MapLayout2D._vec(change.depart, Vector2.ZERO))
		out["depart"] = [at.x, at.y]
	if change.has("sortie"):
		var to := map.to_m(MapLayout2D._vec(change.sortie, Vector2.ZERO))
		(out["sortie"] as Dictionary)["position"] = [to.x, to.y]
	var spots: Dictionary = change.get("cachettes", {})
	for spot: Dictionary in out.get("cachettes", []):
		if spots.has(str(spot.get("id", ""))):
			var at := map.to_m(MapLayout2D._vec(spots[str(spot.id)], Vector2.ZERO))
			spot["position"] = [at.x, at.y]
	return out


## Vrai tant que le passage est à faire : condition tenue et sortie pas encore atteinte.
func is_active() -> bool:
	if place == null or place.state.flags.get(stealth.exit_flag, false):
		return false
	return StoryScene.holds(str(data.get("si", "")), place.state.flags)


func _ready() -> void:
	# Les regards au sol, sous les personnages ; les gardes dans le monde trié en profondeur.
	z_index = -1
	for guard in stealth.guards:
		var cone := Polygon2D.new()
		cone.name = "Regard_" + guard.id
		cone.polygon = _cone_points(guard)
		VisionFan2D.paint(cone, CONE_ALPHA)
		add_child(cone)
		cones.append(cone)
		var body := Figure2D.create(str(data.get("modele", "garde_essomba")), place.layout.scale.x, place.layout.figure_size)
		body.name = "Garde_" + guard.id
		place.world.add_child(body)
		guards.append(body)
	for spot in stealth.hideouts:
		place.story.add_action("cachette_" + str(spot.id), spot.at, float(spot.radius), "SE CACHER",
			_hide, func() -> bool: return is_active() and not stealth.is_hidden())
	place.story.add_action(StealthField.VEIL_ACTION, Vector2.ZERO, 1.0, "VOILE", _veil, can_veil)
	_veil_trigger = place.story.triggers.back() as Dictionary
	for spot in stealth.hideouts:
		hints.append(_hint_at(place.layout.to_px(spot.at)))
	_place_guards(0.0)
	_show(is_active())


## Le bouton VOILE s'offre si la voie est ouverte (dossier 06), hors des cachettes (SE CACHER y suffit).
func can_veil() -> bool:
	if not is_active() or not place.state.flags.get(VEIL_FLAG, false) or not stealth.can_veil():
		return false
	return stealth.hideout_near(place.hero.meters()).is_empty()


func _veil() -> void:
	if stealth.veil():
		UiStyle.vibrate("toucher")
		place.story.banner.notify(str(data.get("voilee", I18n.t("Voilée : personne ne te voit."))), "info")


func _physics_process(delta: float) -> void:
	var active := is_active()
	_show(active)
	if not active or _returning or place.story.is_playing():
		return
	if stealth.is_hidden() and place.hero.input_vector().length() > 0.2:
		stealth.leave()
	var at := place.hero.meters()
	_veil_trigger["position"] = [at.x, at.y]
	match stealth.step(place.hero.meters(), delta):
		Stealth.Status.CAUGHT:
			_on_caught()
		Stealth.Status.ESCAPED:
			place.state.flags[stealth.exit_flag] = true
			place.flag_set.emit(stealth.exit_flag)
			escaped.emit()
	_place_guards(delta)
	_beat_hints(delta)
	# Caché : Kamé s'assombrit et s'efface à demi dans la cachette [D] (retour de Kevin : « rien ne se passe »).
	place.hero.modulate = HIDDEN_TINT if stealth.is_hidden() else Color.WHITE


func _hint_at(at: Vector2) -> Sprite2D:
	var hint := Sprite2D.new()
	hint.name = "Indice_%d" % hints.size()
	hint.texture = Ambience2D.glow_texture()
	hint.position = at
	hint.scale = Vector2(1.4, 0.7)
	hint.modulate = Color(UiTokens.color("OR"), 0.0)
	hint.visible = false
	add_child(hint)
	return hint


func _beat_hints(delta: float) -> void:
	if stealth.is_hidden():
		_searching = 0.0
	_searching += delta
	var alpha := 0.0
	if _searching >= HINT_AFTER:
		alpha = 0.6 if Settings.values.switch("mouvements_reduits") else 0.45 + 0.3 * sin(_searching * 3.0)
	for hint in hints:
		hint.visible = alpha > 0.0
		hint.modulate.a = alpha


func _hide() -> void:
	if stealth.hide(place.hero.meters()):
		UiStyle.vibrate("toucher")
		place.story.banner.notify(I18n.t("Tu te caches. Bouge pour sortir."), "info")


func _on_caught() -> void:
	place.story.banner.notify(str(data.get("vu", I18n.t("Un soldat t'a vu."))), "perte")
	if with_curtain:
		_return_behind_curtain()
	else:
		_send_back()
	caught.emit()


## Kamé repart du début : sans rideau, d'un coup.
func _send_back() -> void:
	place.hero.position = place.layout.to_px(stealth.start)
	place.hero.velocity = Vector2.ZERO
	place.hero.modulate = Color.WHITE
	place.camera.position = place.camera_target()
	place.camera.reset_smoothing()
	stealth.reset()


## Le rideau couvre l'image, Kamé repart du début derrière lui, puis le rideau s'ouvre : plus de
## saut sec de la caméra. Les gardes et le regard se figent pendant ce temps.
func _return_behind_curtain() -> void:
	_returning = true
	place.hero.velocity = Vector2.ZERO
	place.hero.set_physics_process(false)
	var curtain := Curtain2D.create(place)
	await curtain.cover()
	if not is_inside_tree():
		return
	_send_back()
	place.hero.set_physics_process(true)
	_returning = false
	curtain.leave()


func _show(on: bool) -> void:
	visible = on
	for body in guards:
		body.visible = on
	if not on and place.hero != null:
		place.hero.modulate = Color.WHITE


func _place_guards(delta: float) -> void:
	for i in stealth.guards.size():
		var now: Dictionary = stealth.guards[i].state_at(stealth.time)
		var at := place.layout.to_px(now.at as Vector2)
		var look := now.look as Vector2
		var moved := at.distance_to(guards[i].position) > 0.5 and delta > 0.0
		guards[i].position = at
		guards[i].set_motion(look, moved)
		cones[i].position = at
		cones[i].polygon = _cone_points(stealth.guards[i], look)
		VisionFan2D.paint(cones[i], CONE_ALPHA_VEILED if stealth.is_veiled() else CONE_ALPHA)


## Éventail du regard en px : tracé en mètres puis passé par le plan de la carte (la vue de
## trois quarts l'aplatit en profondeur, comme le sol peint).
func _cone_points(guard: Patrol, look: Vector2 = Vector2(0, -1)) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2.ZERO])
	var half := deg_to_rad(guard.half_angle_deg)
	var base := look.angle()
	for i in CONE_STEPS + 1:
		var a := base - half + 2.0 * half * i / CONE_STEPS
		points.append(Vector2.from_angle(a) * guard.view_distance * place.layout.scale)
	return points
