class_name BattleBreath2D
extends Node
## Les combattants peints respirent ([BattleStage2D]) : le corps se soulève depuis les pieds, plus
## vite et plus fort qu'en promenade, chacun à son rythme. Les objets (poteau, mannequin) ne bougent
## pas ; « mouvements réduits » coupe le souffle.

## Part de la hauteur gagnée et perdue à chaque souffle [D].
const DEPTH: float = 0.022
## On souffle plus vite au combat [D].
const HASTE: float = 1.45

var stage: BattleStage2D
var _time: float = 0.0


static func attach(to: BattleStage2D) -> BattleBreath2D:
	var node := BattleBreath2D.new()
	node.name = "Souffle"
	node.stage = to
	to.add_child(node)
	return node


func _process(delta: float) -> void:
	_time += delta * HASTE
	var calm := Settings.values.switch("mouvements_reduits")
	for body in stage.painted_bodies():
		var who := str(body.get_meta("figure", ""))
		var still := calm or who.is_empty() or BodyLife2D.inert(who)
		var pace := BodyLife2D.pace_of(who, Vector2(body.get_parent_node_3d().position.x, 0.0) * 40.0)
		body.scale.y = 1.0 if still else 1.0 - DEPTH * BodyLife2D.exhale(_time + pace * 20.0, pace)
