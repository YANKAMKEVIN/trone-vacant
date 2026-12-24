class_name StealthField
extends Node3D
## Passage discret d'un lieu ([Stealth], `data/recit/discretion/<lieu>.json`) mis en scène : les
## gardes font leur ronde, leur regard est tracé au sol (cône BRAISE), les cachettes offrent le
## bouton SE CACHER. Vu = repris : bannière BRAISE, Kamé revient au départ, rondes du début.
## Atteindre la sortie pose son drapeau (une scène peut alors partir sur ce drapeau).
## Une fois la voie Voile ouverte (`deblocage.voie.voile`), le bouton VOILE suit Sika partout dans
## le passage : quelques secondes sans être vue, puis une recharge ([Stealth]).
## Les gardes sont des volumes temporaires en attendant leurs modèles (fil des personnages 3D).

signal caught
signal escaped

const DIR: String = "res://data/recit/discretion/"
const GUARD_HEIGHT: float = 1.75
const VEIL_FLAG: String = "deblocage.voie.voile"
const VEIL_ACTION: String = "voile_exploration"

var place: Place
var stealth: Stealth
var data: Dictionary = {}
var guards: Array[Node3D] = []
## Où le héros a été vu la dernière fois (rapport du bot).
var caught_at := Vector2.ZERO
var cones: Array[MeshInstance3D] = []
## Déclencheur du bouton VOILE, recollé chaque image sous les pieds de Sika.
var _veil_trigger: Dictionary = {}


## Pose le ou les passages du lieu : une région en a plusieurs (`passages`), jamais actifs ensemble.
static func attach(target: Place) -> bool:
	if not has_data(target.layout.id):
		return false
	var record := DataFile.load_dict(DIR + target.layout.id + ".json")
	var list: Array = record.get("passages", [record])
	for i in list.size():
		var field := StealthField.new()
		field.name = "Discretion" if i == 0 else "Discretion%d" % (i + 1)
		field.place = target
		field.data = list[i]
		field.stealth = Stealth.from_data(list[i])
		target.add_child(field)
	return true


## Le passage en cours, sinon le premier du lieu ; nul s'il n'y en a pas.
static func of(target: Place) -> StealthField:
	var first := target.get_node_or_null("Discretion") as StealthField
	var next := first
	var i := 2
	while next != null:
		if next.is_active():
			return next
		next = target.get_node_or_null("Discretion%d" % i) as StealthField
		i += 1
	return first


static func has_data(place_id: String) -> bool:
	return FileAccess.file_exists(DIR + place_id + ".json")


## Vrai tant que le passage est à faire : condition tenue et sortie pas encore atteinte.
func is_active() -> bool:
	if place == null or place.state.flags.get(stealth.exit_flag, false):
		return false
	return StoryScene.holds(str(data.get("si", "")), place.state.flags)


func _ready() -> void:
	for guard in stealth.guards:
		var body := _guard_volume()
		body.name = "Garde_" + guard.id
		add_child(body)
		guards.append(body)
		var cone := _cone(guard)
		add_child(cone)
		cones.append(cone)
	for spot in stealth.hideouts:
		place.story.add_action("cachette_" + str(spot.id), spot.at, float(spot.radius), "SE CACHER",
			_hide)
		var last := place.story.triggers.back() as Dictionary
		last["si_action"] = func() -> bool: return is_active() and not stealth.is_hidden()
	place.story.add_action(VEIL_ACTION, Vector2.ZERO, 1.0, "VOILE", _veil, can_veil)
	_veil_trigger = place.story.triggers.back() as Dictionary
	_place_guards()
	visible = is_active()


## Le bouton VOILE s'offre si la voie est ouverte, hors des cachettes (SE CACHER y suffit).
func can_veil() -> bool:
	if not is_active() or not place.state.flags.get(VEIL_FLAG, false) or not stealth.can_veil():
		return false
	return stealth.hideout_near(_player_at()).is_empty()


func _veil() -> void:
	if stealth.veil():
		UiStyle.vibrate("toucher")
		place.story.banner.notify(str(data.get("voilee", I18n.t("Voilée : personne ne te voit."))), "info")


func _player_at() -> Vector2:
	return Vector2(place.player.global_position.x, place.player.global_position.z)


func _hide() -> void:
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	if stealth.hide(at):
		UiStyle.vibrate("toucher")


func _physics_process(delta: float) -> void:
	visible = is_active()
	if not visible or place.story.is_playing():
		return
	if stealth.is_hidden() and place.player.read_input().length() > 0.2:
		stealth.leave()
	var at := _player_at()
	_veil_trigger["position"] = [at.x, at.y]
	match stealth.step(at, delta):
		Stealth.Status.CAUGHT:
			_on_caught()
		Stealth.Status.ESCAPED:
			place.state.flags[stealth.exit_flag] = true
			place.flag_set.emit(stealth.exit_flag)
			escaped.emit()
	_place_guards()
	# Voilée : les regards pâlissent, ils glissent sur elle [D].
	for cone in cones:
		(cone.material_override as StandardMaterial3D).albedo_color.a = 0.08 if stealth.is_veiled() else 0.22


func _on_caught() -> void:
	caught_at = _player_at()
	# Cloche du lieu si la donnée en prévoit une (`declencheurs.json` › alerte) ; sinon rien.
	SoundCues.play(SoundCues.guard_alert(place.layout.id))
	place.story.banner.notify(str(data.get("vu", I18n.t("Un soldat t'a vu."))), "perte")
	# Dans une région, le départ n'est pas à la hauteur où l'on a été pris.
	place.player.global_position = Vector3(stealth.start.x,
		place.layout.ground_y(stealth.start.x, stealth.start.y) + 0.05, stealth.start.y)
	place.player.velocity = Vector3.ZERO
	place.camera_rig.snap()
	stealth.reset()
	caught.emit()


func _place_guards() -> void:
	for i in stealth.guards.size():
		var state := stealth.guards[i].state_at(stealth.time)
		var at: Vector2 = state.at
		var look: Vector2 = state.look
		var yaw := atan2(-look.x, -look.y)
		var floor_y := place.layout.ground_y(at.x, at.y)
		guards[i].position = Vector3(at.x, floor_y, at.y)
		guards[i].rotation.y = yaw
		cones[i].position = Vector3(at.x, floor_y + 0.03, at.y)
		cones[i].rotation.y = yaw


## Corps d'un garde : son modèle 3D (« modele » du passage, garde d'Essomba par défaut), qui
## marche ; sans modèle, un volume neutre.
func _guard_volume() -> Node3D:
	var model := CharacterModel.create(str(data.get("modele", "garde_essomba")))
	if model != null:
		model.play("walk")
		return model
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = GUARD_HEIGHT
	body.mesh = capsule
	body.position.y = GUARD_HEIGHT / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("5a2a22")
	body.material_override = material
	root.add_child(body)
	return root


## Cône de vue tracé au sol : un éventail plat, BRAISE translucide, sans ombre ni éclairage.
func _cone(guard: Patrol) -> MeshInstance3D:
	var mesh := ImmediateMesh.new()
	var half := deg_to_rad(guard.half_angle_deg)
	var steps := 12
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in steps:
		var a0 := -half + 2.0 * half * i / steps
		var a1 := -half + 2.0 * half * (i + 1) / steps
		mesh.surface_add_vertex(Vector3.ZERO)
		mesh.surface_add_vertex(Vector3(sin(a1), 0, -cos(a1)) * guard.view_distance)
		mesh.surface_add_vertex(Vector3(sin(a0), 0, -cos(a0)) * guard.view_distance)
	mesh.surface_end()
	var cone := MeshInstance3D.new()
	cone.name = "Regard_" + guard.id
	cone.mesh = mesh
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var color := UiTokens.color("BRAISE")
	color.a = 0.22
	material.albedo_color = color
	cone.material_override = material
	return cone
