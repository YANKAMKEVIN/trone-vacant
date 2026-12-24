class_name RegionWater
extends Node
## Eau d'une région selon le récit ([RegionStory], section `eau`) : avant `si`, les lignes `avant` (la retenue, un filet) ;
## après, les lignes `apres`, et la pièce `cede` (le barrage) n'est plus là. Si l'étape est franchie sous les yeux du
## joueur, la pièce s'enfonce et l'eau monte dans son lit en `duree` secondes.

## Hauteur (m) d'où la rivière remonte dans son lit [D].
const RISE: float = 1.3

var place: Place
var spec: Dictionary = {}
var flowing: bool = false
var _poll: float = 0.0


static func attach(target: Place) -> RegionWater:
	var found: Dictionary = RegionStory.of(target.layout.id).get("eau", {})
	if found.is_empty():
		return null
	var node := RegionWater.new()
	node.name = "Eau"
	node.place = target
	node.spec = found
	target.add_child(node)
	return node


func _ready() -> void:
	flowing = StoryScene.holds(str(spec.si), place.state.flags)
	_show_lines(flowing)
	if flowing:
		_yield_piece(0.0)


func _process(delta: float) -> void:
	_poll += delta
	if flowing or _poll < 0.5:
		return
	_poll = 0.0
	if StoryScene.holds(str(spec.si), place.state.flags):
		release()


func release() -> void:
	flowing = true
	var time := float(spec.get("duree", 4.0))
	_show_lines(true)
	_yield_piece(time * 0.4)
	for line in lines(spec.apres):
		var level := line.position.y
		line.position.y = level - RISE
		create_tween().tween_property(line, "position:y", level, time).set_trans(Tween.TRANS_SINE)
	UiStyle.vibrate("machine")


func lines(names: Array) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for id: String in names:
		var line := place.get_node_or_null("Salle/EauVive/" + id) as Node3D
		if line != null:
			out.append(line)
	return out


func _show_lines(after: bool) -> void:
	for line in lines(spec.avant):
		line.visible = not after
	for line in lines(spec.apres):
		line.visible = after


## La pièce qui retenait l'eau s'enfonce, sans collision dès le premier instant.
func _yield_piece(time: float) -> void:
	var piece := place.find_child(str(spec.cede), true, false) as Node3D
	if piece == null:
		return
	for shape: CollisionShape3D in piece.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)
	if time <= 0.0:
		piece.visible = false
		return
	var fall := create_tween()
	fall.tween_property(piece, "position:y", piece.position.y - 7.0, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_callback(piece.hide)
