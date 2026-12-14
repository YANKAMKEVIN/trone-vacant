class_name CoachLayer2D
extends CoachLayer
## Les premières minutes dans un lieu peint : les mêmes aides qu'en 3D ([CoachLayer],
## `data/tutoriel/aides.json`), lues sur [Place2D]. La caméra est fixe en 2D : son aide est retirée.

var lieu: Place2D


static func attach_2d(target: Place2D) -> CoachLayer2D:
	var layer := CoachLayer2D.new()
	layer.name = "PremieresMinutes"
	layer.layer = 9
	layer.lieu = target
	target.add_child(layer)
	return layer


func _ready() -> void:
	super()
	coach.drop_anchor("camera")


func game_flags() -> Dictionary:
	return lieu.state.flags


func story() -> StoryDirector:
	return lieu.story


func stick() -> TouchStick:
	return lieu.stick


func walk_speed() -> float:
	return (lieu.hero.velocity / lieu.layout.scale).length()


func is_running() -> bool:
	return lieu.hero.running() and walk_speed() > Hero2D.WALK_M_S


func is_sneaking() -> bool:
	return lieu.stealth != null and lieu.stealth.is_active()


func is_hidden() -> bool:
	return lieu.stealth != null and lieu.stealth.stealth != null and lieu.stealth.stealth.is_hidden()


func place_busy() -> bool:
	return lieu.camp != null and lieu.camp.is_open()


func watch_place() -> void:
	if lieu.pickups != null:
		lieu.pickups.harvested.connect(func(point: Dictionary) -> void: coach.observe("action", 1.0,
			{"verbe": HarvestSpots.VERB, "offert": HarvestSpots.ACTION_PREFIX + str(point.get("id", ""))}))
