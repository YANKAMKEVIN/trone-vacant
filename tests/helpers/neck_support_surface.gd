extends RefCounted
## Une nuque repose sur une surface de main courbe : le contact n'est pas forcément le sommet le plus bas.
const Nearest=preload("res://tests/helpers/triangle_nearest.gd")
static func measure(head:Node,hand:Node,radius:=.08)->Dictionary:
 var lowest:=Vector3(0,INF,0);var top:=-INF
 for point:Vector3 in head.points:
  if point.y<lowest.y:lowest=point
 for point:Vector3 in hand.points:top=maxf(top,point.y)
 var support:=INF;var contact:=Vector3.INF;var partner:=Vector3.INF
 var hand_tree:=Nearest.build(hand.triangles)
 var head_tree:=Nearest.build(head.triangles)
 var old:Dictionary=Nearest.nearest(lowest,hand_tree,hand.triangles)
 for point:Vector3 in head.points:
  if point.distance_squared_to(lowest)>radius*radius:continue
  var near:Dictionary=Nearest.nearest(point,hand_tree,hand.triangles)
  var gap:=sqrt(float(near.distance))
  if gap<support:support=gap;contact=point;partner=near.point
 for point:Vector3 in hand.points:
  if point.distance_squared_to(lowest)>radius*radius:continue
  var near:Dictionary=Nearest.nearest(point,head_tree,head.triangles)
  var gap:=sqrt(float(near.distance))
  if gap<support:support=gap;contact=near.point;partner=point
 var intersections:=preload("res://tests/helpers/skin_intersections.gd").measure(hand,head)
 return {"surface":support,"sommet_bas":sqrt(float(old.distance)),"hauteur_main":top-lowest.y,
  "croisements":intersections.crossings,"contact_crane":str(contact),"contact_main":str(partner)}
