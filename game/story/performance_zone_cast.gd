extends RefCounted
## Corps déjà présents : le héros les contourne ; personne n’est téléporté pour libérer sa route.
static func prepare(place:Place,spec:Dictionary) -> void:
 var zone:Dictionary=spec.get("contourne_zone",{})
 var obstacles:Array=[];var margin:=maxf(.1,float(zone.get("marge_acteurs",.65)))
 for who:String in zone.get("acteurs",[]):
  var body:=StagingCast.find(place,place.story.cast,who)
  var node:Node3D=body.get("body") if body.get("body")!=null else body.get("frame")
  if node==null:continue
  if not node.is_visible_in_tree():continue
  var at:=place.to_local(node.global_position)
  obstacles.append(Rect2(Vector2(at.x-margin,at.z-margin),Vector2.ONE*margin*2.))
 if not obstacles.is_empty():spec["_obstacles_contour"]=obstacles
