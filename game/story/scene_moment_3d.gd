extends RefCounted
## Heure explicite d'un carton 3D ; les anciennes reprises retrouvent aussi leur nuit.
const Moment=preload("res://game/world/place_moment.gd")

static func callback(d:StoryDirector,step:Dictionary)->Callable:
 var moment:=str(step.get("moment_3d",""))
 if moment.is_empty() or not d.host.casts_3d():return Callable()
 return _apply.bind(weakref(d),moment)

static func _apply(holder:WeakRef,moment:String):
 var d:=holder.get_ref() as StoryDirector
 if d==null or not d.is_inside_tree() or not d.host.casts_3d():return
 if not Moment.apply(d.place,moment):push_error("Heure de récit 3D indisponible : "+moment)

static func restore(d:StoryDirector):
 if not d.host.casts_3d() or d.runner==null:return
 var moment:=""
 for i in d.runner.index:
  var step:Dictionary=d.runner.scene.steps[i]
  if str(step.get("evenement",""))=="carton" and step.has("moment_3d"):moment=str(step.moment_3d)
 if not moment.is_empty():_apply(weakref(d),moment)
