extends RefCounted
## Une orientation demandée suit le vrai héros, sans déplacer l'interlocuteur.
static func prepare(place:Place,frames:Array)->void:
 var hero:=place.to_local(place.player.global_position)
 for frame:Dictionary in frames:
  if not bool(frame.get("vers_joueur",false)):continue
  var p:Array=frame.position;var direction:=Vector2(hero.x-float(p[0]),hero.z-float(p[1]))
  if direction.length()>.1:frame.yaw=rad_to_deg(atan2(-direction.x,-direction.y))
