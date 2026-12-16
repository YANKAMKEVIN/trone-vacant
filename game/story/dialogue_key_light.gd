class_name DialogueKeyLight
extends Node3D
## Lumière latérale d'un plan serré de dialogue : un projecteur sans ombre portée, qui se fond à
## l'entrée du plan et s'éteint à la sortie. Où et quand : [DialogueKey]. Sans effet aux niveaux
## de graphismes absents de `lumiere.niveaux` ni en mouvements réduits (allumage sans fondu).

var data: Dictionary = {}
var light: SpotLight3D
var _target: float = 0.0
var _fade: float = 0.35


static func attach(parent: Node3D, settings: Dictionary) -> DialogueKeyLight:
	var node := DialogueKeyLight.new()
	node.name = "LumiereDialogue"
	node.data = settings
	parent.add_child(node)
	return node


func _ready() -> void:
	light = SpotLight3D.new()
	light.name = "Clef"
	light.shadow_enabled = false
	light.light_energy = 0.0
	light.spot_range = float(data.get("portee", 4.5))
	light.spot_angle = float(data.get("ouverture_deg", 36.0))
	light.light_color = Color.html(str(data.get("couleur", "ffd9a8")))
	light.visible = false
	add_child(light)
	_fade = float(data.get("fondu", 0.35))


## Éclaire le visage [param face] pour le plan [param kind], vu de [param eye].
func show_shot(kind: String, face: Vector3, eye: Vector3, side: float, tier: String,
		instant: bool) -> void:
	if not DialogueKey.applies(kind, tier, data):
		hide_shot(instant)
		return
	light.global_position = DialogueKey.position(face, eye, side, data)
	light.look_at(face + Vector3.UP * 0.02, Vector3.UP)
	light.visible = true
	_set_target(DialogueKey.energy(kind, data), instant)


func hide_shot(instant: bool) -> void:
	_set_target(0.0, instant)


func _set_target(energy: float, instant: bool) -> void:
	_target = energy
	if instant or _fade <= 0.0:
		light.light_energy = energy
		light.visible = energy > 0.0


func _process(delta: float) -> void:
	if light == null or is_equal_approx(light.light_energy, _target):
		return
	light.light_energy = move_toward(light.light_energy, _target,
		maxf(_target, 3.0) * delta / maxf(_fade, 0.01))
	if _target <= 0.0 and light.light_energy <= 0.001:
		light.light_energy = 0.0
		light.visible = false
