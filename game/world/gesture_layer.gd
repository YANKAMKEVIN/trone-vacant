class_name GestureLayer
extends Node
## Les passages d'un lieu (section `passages`) offerts au bouton d'action : SAUTER un fossé,
## GRIMPER sur un rebord (DESCENDRE au retour), ENJAMBER un tronc, SE GLISSER sous une branche,
## PLANER au-dessus du vide (le souffle d'Alma : seulement si Alma ou Sika est de l'équipe).
## Le héros fait le geste ([method Player.perform]) le long de la trajectoire de
## [GestureMotion] ; l'arrivée est posée sur le sol trouvé sous l'extrémité.

## Hauteur d'où l'on cherche le sol sous une extrémité (m au-dessus du héros).
const PROBE_UP: float = 4.0
const PROBE_DOWN: float = 12.0

var place: Place
var motion: GestureMotion = GestureMotion.load_default()
## Offres posées : id → {geste, from, to}.
var offers: Dictionary = {}


## Pose les passages de [param target] ; rend null s'il n'en a pas.
static func attach(target: Place) -> GestureLayer:
	var passages: Variant = target.layout.data.get("passages", [])
	if not passages is Array or (passages as Array).is_empty() or target.story == null:
		return null
	var layer := GestureLayer.new()
	layer.name = "Gestes"
	layer.place = target
	target.add_child(layer)
	for passage: Variant in passages:
		if passage is Dictionary:
			layer._add(passage)
	return layer


func _add(passage: Dictionary) -> void:
	_mark_anchor(passage)
	var condition := str(passage.get("si", ""))
	for offer in motion.offers(passage):
		var id := "geste_" + str(offer.id)
		offers[id] = offer
		place.story.add_action(id, offer.from, motion.radius, str(offer.verbe),
			do.bind(id), func() -> bool: return _allowed(id, condition))


## Un passage d'accroche pose un anneau lumineux au point d'ancrage, au-dessus de l'arrivée :
## le joueur voit où la corde va.
func _mark_anchor(passage: Dictionary) -> void:
	var height := motion.anchor_height(str(passage.get("geste", "")))
	var b: Variant = passage.get("b", [])
	if height <= 0.0 or not b is Array or b.size() < 2:
		return
	var at := Vector2(float(b[0]), float(b[1]))
	var ring := GrappleFx.make_anchor()
	ring.position = Vector3(at.x, floor_at(at) + height, at.y)
	place.add_child(ring)


func _allowed(id: String, condition: String) -> bool:
	if not place.player.gesture.is_empty():
		return false
	if condition != "" and not StoryScene.holds(condition, place.state.flags):
		return false
	var offer: Dictionary = offers[id]
	var party := place.state.party
	if not motion.team_allows(str(offer.geste), party.chief, party.active):
		return false
	# Offert seulement tourné vers l'autre bout (pas en lui tournant le dos).
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	var toward: Vector2 = (offer.to as Vector2) - at
	var facing := Vector2(-sin(place.player.facing), -cos(place.player.facing))
	return toward.length() < 0.01 or facing.dot(toward.normalized()) > 0.2


## Fait le geste de l'offre [param id] (le bouton d'action, ou le bot).
func do(id: String) -> bool:
	var offer: Dictionary = offers.get(id, {})
	if offer.is_empty():
		return false
	var to: Vector2 = offer.to
	return place.player.perform(str(offer.geste), Vector3(to.x, floor_at(to), to.y), motion)


## Hauteur du sol en (x, z) : relief du lieu tracé, sinon un rayon vers le bas (rebord, marche).
func floor_at(at: Vector2) -> float:
	if place.layout.trail != null:
		return place.layout.ground_y(at.x, at.y) + 0.02
	var space := place.get_world_3d().direct_space_state
	var top := place.player.global_position.y + PROBE_UP
	var query := PhysicsRayQueryParameters3D.create(Vector3(at.x, top, at.y),
		Vector3(at.x, top - PROBE_DOWN, at.y))
	query.exclude = [place.player.get_rid()]
	var hit := space.intersect_ray(query)
	return float((hit.position as Vector3).y) if not hit.is_empty() else place.player.global_position.y
