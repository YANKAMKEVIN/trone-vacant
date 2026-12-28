extends RefCounted
## Le nouveau compagnon reste visible après le dialogue, sans changer l'équipe ni son ordre.
## Le transfert différé attend le retrait du corps de récit et la libération de sa pose.
static func prepare(place: Place, who: String) -> void:
 if who.is_empty() or place.story.cast == null: return
 var source := StagingCast.find(place,place.story.cast,who)
 var body: Node3D = source.get("body")
 if body == null or not body.is_visible_in_tree(): return
 _transfer.call_deferred(weakref(place),who,body.global_transform)

static func _transfer(holder: WeakRef, who: String, at: Transform3D) -> void:
 var place := holder.get_ref() as Place
 if place == null or not place.is_inside_tree() or place.followers == null: return
 # Une autre scène peut avoir démarré dans la même frame : ne pas reprendre sa distribution.
 if place.story.runner != null or place.story.cast.shows(who): return
 place.followers.focus(who)
 place.followers.snap()
 for follower: Dictionary in place.followers.followers:
  if who not in [str(follower.id),str(follower.figure)]: continue
  var body: Node3D = follower.body
  body.global_transform = at
  follower.yaw = at.basis.get_euler().y
  follower.speed = 0.0
  body.show()
  return
