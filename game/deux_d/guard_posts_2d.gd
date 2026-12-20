class_name GuardPosts2D
extends Node2D
## Les ennemis visibles d'un lieu du jeu 2D : chaque groupe posté (`data/battle/placements`,
## ni « sur_demande » ni battu, « si » et moment tenus) monte la garde à l'endroit où il
## combattra, avec le guet du jeu 3D ([EncounterWatch], en mètres du récit). Figures peintes
## (silhouette neutre sans planche), regard en éventail BRAISE au sol comme les gardes du
## passage discret. La carte peut replacer un poste sur sa peinture (`postes.<id>` : centre en px).
## Quand le guet donne une ouverture (avantage, normal, embuscade), [signal
## spotted] part et [EncounterField2D] lance le combat.

signal spotted(id: String, opening: String)

## Opacité de l'éventail au sol [D] (celle du passage discret).
const CONE_ALPHA: float = 0.4
const CONE_STEPS: int = 14
## Regard allumé pendant l'alerte [D], durée de l'alerte (s) et du fondu des gardes battus [D].
const ALERT_ALPHA: float = 0.62
const ALERT_SECONDS: float = 0.55
const ALERT_CALM_SECONDS: float = 0.3
const FADE_SECONDS: float = 0.5
## Répit après une fuite (s) si le fichier n'en donne pas [D].
const DEFAULT_RESPITE: float = 4.0

## Écart de côté entre deux gardes d'un même poste, en part de leur taille [D].
const BODY_GAP: float = 0.6

var place: Place2D
## Le combat du lieu : le guet se tait pendant un combat.
var field: EncounterField2D
var settings: Dictionary = {}
## Un poste : {id, rencontre, watch, figures, cone, repit}.
var posts: Array[Dictionary] = []


static func create(target: Place2D, guet: Dictionary) -> GuardPosts2D:
	var node := GuardPosts2D.new()
	node.name = "Postes"
	node.place = target
	node.settings = guet
	return node


func _ready() -> void:
	# L'éventail sous les personnages, les figures dans le monde trié en profondeur.
	z_index = -1


## Poste le groupe [param entry] (une rencontre du fichier de placements).
func post(entry: Dictionary) -> Dictionary:
	var terrain: Dictionary = entry.get("terrain", {})
	var centre_a: Array = terrain.get("centre", [0.0, 0.0])
	var centre := Vector2(float(centre_a[0]), float(centre_a[1]))
	var turn := deg_to_rad(float(terrain.get("yaw_deg", 0.0)))
	var regard := deg_to_rad(float(entry.get("regard_deg", 0.0)))
	var preview := Battle.create(BattleCatalog.shared(), String(entry["rencontre"]), 1)
	var spots := BattleStage.layout(preview)
	var spots_m: Array[Vector2] = []
	var middle := Vector2.ZERO
	var enemies := preview.side_of(Combatant.ENEMY)
	for c in enemies:
		var spot := spots[c.uid] as Vector3
		spots_m.append(centre + Vector2(spot.x, spot.z).rotated(-turn))
		middle += spots_m[-1]
	middle /= maxf(1.0, enemies.size())
	# La carte replace le groupe sur sa peinture : son milieu au point donné (px).
	var moved: Dictionary = place.layout.data.get("postes", {})
	if moved.has(String(entry["id"])):
		var target := place.layout.to_m(MapLayout2D._vec(moved[String(entry["id"])], place.layout.to_px(middle)))
		for i in spots_m.size():
			spots_m[i] += target - middle
		middle = target
	var figures: Array[Figure2D] = []
	for i in enemies.size():
		var c: Combatant = enemies[i]
		var profile: Dictionary = preview.catalog.fighters.get(c.base_id, {})
		var body := Figure2D.create(String(profile.get("figure", "garde_essomba")), place.layout.scale.x, place.layout.figure_size)
		body.name = "Garde_" + c.uid.replace("#", "_")
		body.position = place.layout.to_px(spots_m[i])
		body.facing = Figure2D.yaw_name(regard)
		place.world.add_child(body)
		figures.append(body)
	_side_by_side(figures)
	var watch := EncounterWatch.create(middle, regard, settings)
	var cone := Polygon2D.new()
	cone.name = "Regard_" + String(entry["id"])
	cone.position = place.layout.to_px(middle)
	add_child(cone)
	var g := {"id": String(entry["id"]), "rencontre": String(entry["rencontre"]), "watch": watch,
		"figures": figures, "cone": cone, "repit": 0.0}
	posts.append(g)
	_draw_cone(g)
	return g


## Deux gardes l'un derrière l'autre se cachent sur une peinture : ils s'écartent de côté, dans le
## même ordre (défaut vu aux jardins le 14/12), sans entrer dans un mur.
func _side_by_side(figures: Array[Figure2D]) -> void:
	var row: Array[Figure2D] = figures.duplicate()
	row.sort_custom(func(a: Figure2D, b: Figure2D) -> bool: return a.position.x < b.position.x)
	for i in range(1, row.size()):
		var left := row[i - 1]
		var right := row[i]
		var lack := left.height_px * BODY_GAP - (right.position.x - left.position.x)
		if lack <= 0.0 or absf(right.position.y - left.position.y) > left.height_px:
			continue
		if i == 1 and not place.layout.blocked(left.position - Vector2(lack / 2.0, 0.0)):
			left.position.x -= lack / 2.0
			lack /= 2.0
		if not place.layout.blocked(right.position + Vector2(lack, 0.0)):
			right.position.x += lack


## Le poste du groupe [param id], ou {}.
func find(id: String) -> Dictionary:
	for g in posts:
		if String(g["id"]) == id:
			return g
	return {}


## Retire le poste [param id] (groupe battu). Avec [param fade], les gardes s'effacent au lieu
## de disparaître d'un coup (retour du combat à l'exploration).
func remove(id: String, fade: bool = false) -> void:
	var g := find(id)
	if g.is_empty():
		return
	posts.erase(g)
	(g["cone"] as Node).queue_free()
	var calm := Settings.values.switch("mouvements_reduits")
	for body: Figure2D in g["figures"]:
		if not fade or calm or not body.is_inside_tree():
			body.queue_free()
			continue
		var tween := body.create_tween()
		tween.tween_property(body, "modulate:a", 0.0, FADE_SECONDS)
		tween.tween_callback(body.queue_free)


## Temps d'alerte : un « ! » sur chaque garde du poste [param id] et son regard qui s'allume, puis
## rend la main (le rideau du combat tombe ensuite). Court avec « mouvements réduits ».
func alert(id: String) -> void:
	var g := find(id)
	if g.is_empty() or not visible:
		return
	var calm := Settings.values.switch("mouvements_reduits")
	SoundCues.play(SoundCues.guard_alert(place.layout.id))
	for body: Figure2D in g["figures"]:
		AlertMark2D.over(body, calm)
	VisionFan2D.paint(g["cone"] as Polygon2D, ALERT_ALPHA)
	await get_tree().create_timer(ALERT_CALM_SECONDS if calm else ALERT_SECONDS, false).timeout


## Efface les « ! » du poste [param id] (derrière le rideau du combat).
func clear_alert(id: String) -> void:
	var g := find(id)
	if g.is_empty():
		return
	for body: Figure2D in g["figures"]:
		var mark := body.get_node_or_null("Alerte")
		if mark != null:
			mark.queue_free()
	_draw_cone(g)


## Le groupe [param id] a fui : il reste, sans voir Kamé pendant un répit.
func rest(id: String) -> void:
	var g := find(id)
	if not g.is_empty():
		g["repit"] = float(settings.get("repit", DEFAULT_RESPITE))


## Montre ou cache les postes (le combat les efface avec le reste du lieu).
func show_posts(on: bool) -> void:
	visible = on
	for g in posts:
		for body: Figure2D in g["figures"]:
			body.visible = on


## Avance le guet de [param delta] secondes ; rend vrai si un combat part.
func step(delta: float) -> bool:
	var at := place.hero.meters()
	for g in posts:
		var watch: EncounterWatch = g["watch"]
		if float(g["repit"]) > 0.0:
			g["repit"] = float(g["repit"]) - delta
			watch.time += delta
			_draw_cone(g)
			continue
		var opening := watch.step(delta, at, place.hero.facing)
		_draw_cone(g)
		if not opening.is_empty():
			spotted.emit(String(g["id"]), opening)
			return true
	return false


func _physics_process(delta: float) -> void:
	if place == null or place.hero == null or not visible or place.story.is_playing():
		return
	if field != null and field.busy:
		return
	step(delta)


## Éventail du regard en px : tracé en mètres puis passé par le plan de la carte ; pâle
## pendant le répit.
func _draw_cone(g: Dictionary) -> void:
	var watch: EncounterWatch = g["watch"]
	var cone: Polygon2D = g["cone"]
	var points := PackedVector2Array([Vector2.ZERO])
	var base := EncounterWatch.direction(watch.gaze_yaw()).angle()
	for i in CONE_STEPS + 1:
		var a := base - watch.half_angle + 2.0 * watch.half_angle * i / CONE_STEPS
		points.append(Vector2.from_angle(a) * watch.sight_range * place.layout.scale)
	cone.polygon = points
	VisionFan2D.paint(cone, CONE_ALPHA * (0.3 if float(g["repit"]) > 0.0 else 1.0))
