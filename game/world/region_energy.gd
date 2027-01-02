class_name RegionEnergy
extends Node
## Lumière et souffle des machines d'une région selon le récit ([RegionStory]) : presque éteintes quand
## le Tribut a pris les cristaux ; à leur retour, la lumière repart du grand arbre et gagne la plaine.

## Force des halos quand le village est rallumé [D].
const RELIT: float = 1.9
## Attente la plus longue avant que la lumière revienne sans ouverture filmée (s) [D].
const HOLD: float = 14.0
## Les halos du sol s'allument quand la vague a passé la place (m) [D].
const HALO_AT: float = 32.0

var place: Place
var story: Dictionary = {}
var _poll: float = 0.0
var _hold: float = 0.0
## Rayon atteint par la vague (m) ; négatif : pas de vague en cours.
var wave: float = -1.0
var _lit: bool = false
var _devices: Dictionary = {}


static func attach(target: Place) -> RegionEnergy:
	KitWind.reset_energy()
	var found := RegionStory.of(target.layout.id)
	if found.is_empty():
		return null
	KitWind.set_free_flames(bool(found.get("flammes", false)))
	var node := RegionEnergy.new()
	node.name = "Energie"
	node.place = target
	node.story = found
	target.add_child(node)
	return node


func _ready() -> void:
	var awakening: Dictionary = story.get("eveil", {})
	var flags := place.state.flags
	if not awakening.is_empty() and StoryScene.holds(str(awakening.si), flags) \
			and not bool(flags.get(str(awakening.drapeau), false)):
		if place.shots_enabled and not Settings.values.switch("mouvements_reduits"):
			# L'ouverture du serment ([SceneOpening]) choisit l'instant ; sans elle, on n'attend pas longtemps.
			KitWind.set_energy(RegionStory.energy(story, _dim()))
			_glow(false)
			_hold = HOLD
		else:
			awaken()
	else:
		_settle()
		_glow(KitWind.energy > 0.5)


func _exit_tree() -> void:
	KitWind.reset_energy()


## La lumière revient, une seule fois par partie.
func awaken() -> void:
	var awakening: Dictionary = story.get("eveil", {})
	var flags := place.state.flags
	if awakening.is_empty() or bool(flags.get(str(awakening.drapeau), false)) \
			or not StoryScene.holds(str(awakening.si), flags):
		return
	_hold = 0.0
	flags[str(awakening.drapeau)] = true
	_begin(awakening)


func _process(delta: float) -> void:
	if _hold > 0.0:
		_hold -= delta
		if _hold <= 0.0:
			awaken()
		return
	if wave >= 0.0:
		var awakening: Dictionary = story.eveil
		wave += delta * float(awakening.rayon) / float(awakening.duree)
		KitWind.set_wave(_centre(awakening), wave)
		if wave >= HALO_AT and not _lit:
			_glow(true)
		if wave >= float(awakening.rayon):
			wave = -1.0
			KitWind.reset_energy()
			_glow(true)
		return
	_poll += delta
	if _poll > 0.5:
		_poll = 0.0
		# Une étape franchie dans le lieu même (la source libérée) : la vague part aussitôt.
		awaken()
		if wave < 0.0:
			_settle()


## Drapeaux de la province éteinte : le fond sur lequel la vague avance.
func _dim() -> Dictionary:
	return story.get("repos", {"ch5.etape": "tribut"})


func _begin(awakening: Dictionary) -> void:
	if Settings.values.switch("mouvements_reduits"):
		wave = -1.0
		KitWind.reset_energy()
		_glow(true)
		return
	wave = 0.0
	KitWind.set_energy(1.0)
	KitWind.set_rest(RegionStory.energy(story, _dim()))
	KitWind.set_wave(_centre(awakening), 0.0)
	_glow(false)
	UiStyle.vibrate("machine")


func _settle() -> void:
	_devices_follow_story()
	var value := RegionStory.energy(story, place.state.flags)
	if not is_equal_approx(value, KitWind.energy):
		KitWind.set_energy(value)
		_glow(value > 0.5)


## Les halos reconstruits à une nouvelle heure gardent l'état des machines, sans relancer la vague.
func refresh_lighting() -> void:
	var on := RegionStory.energy(story, place.state.flags) > 0.5
	if wave >= 0.0 or _hold > 0.0: on = _lit
	_glow(on)


## Halos peints au sol ([VillageGlow]) : éteints avec les machines, plus larges de lumière une fois les
## cristaux revenus. On règle les enfants : le nœud lui-même appartient au niveau de graphismes.
func _glow(on: bool) -> void:
	_lit = on
	var lights := place.get_node_or_null(VillageGlow.NODE_NAME)
	if lights == null:
		return
	var back := StoryScene.holds(str((story.get("eveil", {}) as Dictionary).get("si", "")), place.state.flags)
	for node: MeshInstance3D in lights.get_children():
		node.visible = on
		var strength := RELIT if back else 1.0
		(node.material_override as StandardMaterial3D).albedo_color = Color(strength, strength, strength, 1.0)


func _centre(awakening: Dictionary) -> Vector3:
	var at: Array = awakening.centre
	return Vector3(at[0], place.layout.ground_y(at[0], at[1]), at[1])


## Les réparations sont locales : rendre le puits ne libère ni le village ni ses autres machines.
func _devices_follow_story() -> void:
	for device: Dictionary in story.get("secours", []):
		var id := str(device.batisse)
		var value := float(device.energie) if StoryScene.holds(str(device.si), place.state.flags) else 0.0
		if is_equal_approx(float(_devices.get(id, -1.0)), value):
			continue
		var body := place.get_node_or_null("Salle/Batisses/" + id)
		if body == null:
			continue
		_devices[id] = value
		var motion := body.get_node_or_null("Vent") as WindMotion
		if motion != null:
			motion.local_energy = value
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			var material := mesh.material_override as ShaderMaterial
			if material != null and material.shader == KitWind.SHADER:
				mesh.set_instance_shader_parameter("secours", value)
