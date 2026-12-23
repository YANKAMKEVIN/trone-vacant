class_name WindMotion
extends Node
## Mouvement d'une pièce du vent ([KitWind]) : les nœuds `tourne_*` tournent autour de leur axe, le
## nœud `flotte` monte et descend doucement. Rien ne bouge au loin ni avec « mouvements réduits ».

## Portée par défaut : au-delà, la pièce est trop petite à l'écran pour qu'on voie ses anneaux tourner (m) [D].
const REACH: float = 60.0
## Tours par seconde, et montée du nœud qui flotte (m, s) [D].
const SPIN: float = 0.055
const RISE: float = 0.07
const PERIOD: float = 5.2

var spinners: Array[Dictionary] = []
var floating: Node3D
var reach: float = REACH
## Énergie rendue à cet appareil, indépendamment de la province.
var local_energy: float = 0.0
var _phase: float = 0.0
var _time: float = 0.0
## Images entre deux coups d'œil à la distance : une centaine de pièces, presque toutes trop loin [D].
const LOOK: int = 24
## Décalé d'une pièce à l'autre au premier passage, pour ne pas regarder toutes ensemble.
var _wait: int = 0
var _near: bool = false


func setup(model: Node3D, seed_value: int) -> void:
	_phase = float(absi(seed_value) % 1000) / 1000.0 * TAU
	floating = model.find_child("flotte", true, false) as Node3D
	var rank := 0
	for node in model.find_children("tourne_*", "Node3D", true, false):
		if node is MeshInstance3D:
			continue
		# Les anneaux d'un même cristal tournent en sens contraires, à des allures différentes.
		var way := 1.0 if rank % 2 == 0 else -0.7
		spinners.append({"node": node, "rest": (node as Node3D).basis, "speed": way * SPIN * TAU})
		rank += 1


func _process(delta: float) -> void:
	_wait -= 1
	if _wait < 0:
		_wait = LOOK + get_index() % 7
		_near = _in_reach()
	if not _near:
		return
	# Sans cristaux, les machines tournent à peine.
	_time += delta * maxf(0.08, maxf(KitWind.energy, local_energy))
	advance(_time)


func _in_reach() -> bool:
	var camera := get_viewport().get_camera_3d()
	var body := get_parent() as Node3D
	return camera != null and body != null and not Settings.values.switch("mouvements_reduits") \
		and camera.global_position.distance_to(body.global_position) <= reach


## Pose la pièce à l'instant [param time] (s).
func advance(time: float) -> void:
	for spinner in spinners:
		(spinner.node as Node3D).basis = (spinner.rest as Basis) * Basis(Vector3.UP, time * float(spinner.speed) + _phase)
	if floating != null:
		floating.position.y = sin(time * TAU / PERIOD + _phase) * RISE
