extends RefCounted
## Un acteur réel garde sa place, mais une nouvelle prise remplace sa pose au lieu de les empiler.

static func release_previous(place: Place, spec: Dictionary) -> void:
 for who: String in spec.get("acteurs", {}):
  for node: Node in place.get_children():
   if node is ScenePerformance and node.actors.has(who):
    _release(node, who, false)
    if node.actors.is_empty() and bool(node.spec.get("cede_au_recit",false)): node.queue_free()

static func release_all(take: ScenePerformance, deferred: bool = false) -> void:
 for who: String in take.actors.keys(): _release(take, who, deferred)

static func _release(take: ScenePerformance, who: String, deferred: bool) -> void:
 var actor: Dictionary = take.actors[who]
 if is_instance_valid(actor.pose):
  if deferred: actor.pose.queue_free()
  else: actor.pose.free()
 if is_instance_valid(actor.model):
  var face := FaceLife.of(actor.model)
  if face != null:
   face.look(Vector3.INF)
   face.feel("")
  if take.spec.get("repos_fixe",{}).has(who) and not actor.model.player.is_playing():
   actor.model.play("idle")
  actor.model.remove_meta("garde_pose")
  if take.place.followers != null: take.place.followers.release(actor.body)
  if actor.model.life != null: actor.model.life.external = actor.life
 take.actors.erase(who)
