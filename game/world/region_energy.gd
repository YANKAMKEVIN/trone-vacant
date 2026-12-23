class_name RegionEnergy
extends Node
## Lumière et souffle des machines d'une région selon le récit ([RegionStory]) : presque éteintes quand
## le Tribut a pris les cristaux ; à leur retour, la lumière repart du grand arbre et gagne la plaine.

## Force des halos quand le village est rallumé [D].
const RELIT: float = 1.9

var place: Place
var story: Dictionary = {}
var _poll: float = 0.0
## Rayon atteint par la vague (m) ; négatif : pas de vague en cours.
var wave: float = -1.0


static func attach(target: Place) -> RegionEnergy:
	KitWind.reset_energy()
	var found := RegionStory.of(target.layout.id)
	if found.is_empty():
		return null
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
		flags[str(awakening.drapeau)] = true
		_begin(awakening)
	else:
		_settle()
		_glow(KitWind.energy > 0.5)


func _exit_tree() -> void:
	KitWind.reset_energy()


func _process(delta: float) -> void:
	if wave >= 0.0:
		var awakening: Dictionary = story.eveil
		wave += delta * float(awakening.rayon) / float(awakening.duree)
		KitWind.set_wave(_centre(awakening), wave)
		if wave >= float(awakening.rayon):
			wave = -1.0
			KitWind.reset_energy()
			_glow(true)
		return
	_poll += delta
	if _poll > 0.5:
		_poll = 0.0
		_settle()


func _begin(awakening: Dictionary) -> void:
	wave = 0.0
	KitWind.set_energy(1.0)
	KitWind.set_rest(RegionStory.energy(story, {"ch5.etape": "tribut"}))
	KitWind.set_wave(_centre(awakening), 0.0)
	_glow(true)
	UiStyle.vibrate("machine")


func _settle() -> void:
	var value := RegionStory.energy(story, place.state.flags)
	if not is_equal_approx(value, KitWind.energy):
		KitWind.set_energy(value)
		_glow(value > 0.5)


## Halos peints au sol ([VillageGlow]) : éteints avec les machines, plus larges de lumière une fois les
## cristaux revenus. On règle les enfants : le nœud lui-même appartient au niveau de graphismes.
func _glow(on: bool) -> void:
	var lights := place.get_node_or_null(VillageGlow.NODE_NAME)
	if lights == null:
		return
	var back := StoryScene.holds(str((story.get("eveil", {}) as Dictionary).get("si", "")), place.state.flags)
	for node: MeshInstance3D in lights.get_children():
		node.visible = on
		(node.material_override as StandardMaterial3D).albedo_color = Color.WHITE * (RELIT if back else 1.0)


func _centre(awakening: Dictionary) -> Vector3:
	var at: Array = awakening.centre
	return Vector3(at[0], place.layout.ground_y(at[0], at[1]), at[1])
