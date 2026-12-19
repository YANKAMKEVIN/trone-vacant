class_name ParalysisArcs2D
extends MeshInstance3D
## La paralysie qui se voit : de petits arcs courent sur le corps peint et il bleuit, tant que
## l'effet tient (et au moins [constant LEAST] secondes, pour qu'on le lise, même en tombant).

const LEAST: float = 2.5
const FLICKER: float = 0.11
const TINT: Color = Color(0.25, 0.65, 1.0, 0.6)

var stage: BattleStage2D
var struck: Combatant
var _ghost: Sprite3D
var _age: float = 0.0
var _next: float = 0.0
var _rng := RandomNumberGenerator.new()


static func attach(on: BattleStage2D, target: Combatant) -> ParalysisArcs2D:
	var arcs := ParalysisArcs2D.new()
	arcs.name = "Paralysie"
	arcs.stage = on
	arcs.struck = target
	arcs.mesh = ImmediateMesh.new()
	arcs.material_override = StrayBolt2D._ink()
	on.figure(target.uid).add_child(arcs)
	return arcs


func _process(delta: float) -> void:
	_age += delta * stage.speed
	var body := get_parent().get_node_or_null("Peint") as Sprite3D
	if body == null or (_age > LEAST and not struck.has_effect("paralysie")):
		if _ghost != null:
			_ghost.queue_free()
		queue_free()
		return
	_follow(body)
	_next -= delta * stage.speed
	if _next > 0.0:
		return
	_next = FLICKER
	_redraw(float(get_parent().get_meta("taille", 1.7)))


## Voile bleu sur le corps, image par image (sans toucher à sa teinte, que les coups changent).
func _follow(body: Sprite3D) -> void:
	if _ghost == null:
		_ghost = Sprite3D.new()
		_ghost.billboard = body.billboard
		_ghost.shaded = false
		_ghost.render_priority = 1
		body.add_child(_ghost)
	_ghost.texture = body.texture
	_ghost.hframes = body.hframes
	_ghost.vframes = body.vframes
	_ghost.frame = body.frame
	_ghost.pixel_size = body.pixel_size
	_ghost.offset = body.offset
	_ghost.modulate = Color(TINT, TINT.a * _rng.randf_range(0.6, 1.0))


func _redraw(height: float) -> void:
	var drawing := mesh as ImmediateMesh
	drawing.clear_surfaces()
	for i in 6:
		var at := Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(0.15, 0.9) * height, 0.05)
		var points: Array[Vector3] = [at]
		for j in 4:
			at += Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(-0.16, 0.16), 0.0)
			points.append(at)
		StrayBolt2D.ribbon(drawing, points, 0.11, StrayBolt2D.GLOW)
		StrayBolt2D.ribbon(drawing, points, 0.035, StrayBolt2D.CORE)
