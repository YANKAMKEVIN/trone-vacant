extends RefCounted
## Une réaction sobre appartient aux seuls compagnons déjà visibles, sur leurs vrais appuis.
## Aucun recrutement, changement d’ordre, corps supplémentaire ni drapeau persistant.

static func prepare(spec: Dictionary, place: Place) -> void:
 var rule: Dictionary = spec.get("compagnons_temoins",{})
 if rule.is_empty() or place == null or place.followers == null: return
 var target := StagingCast.find(place,place.story.cast,str(rule.get("regard","")))
 if target.is_empty(): return
 var point := StagingCast.face_of(target,1.48)
 if not spec.has("poses"): spec.poses = {}
 if not spec.has("acteurs"): spec.acteurs = {}
 spec.poses["temoin_compagnon"] = rule.get("pose",{}).duplicate(true)
 var rank := 0
 for follower: Dictionary in place.followers.followers:
  var body := follower.body as Node3D
  var who := str(follower.id)
  if not body.is_visible_in_tree() or spec.acteurs.has(who): continue
  var at := place.to_local(body.global_position)
  var toward := Vector2(point.x-body.global_position.x,point.z-body.global_position.z)
  var yaw := rad_to_deg(atan2(-toward.x,-toward.y)) if toward.length() > .1 else rad_to_deg(body.rotation.y)
  var end := {"temps":float(spec.duree),"position":[at.x,at.z],"yaw":yaw,
   "pose":"temoin_compagnon","regard":str(rule.regard),
   "humeur":str(rule.get("humeur","tristesse")),"expression":float(rule.get("expression",.55))}
  var first: Dictionary = end.duplicate(true)
  first.temps = 0.0
  first.yaw = rad_to_deg(body.rotation.y)
  if not bool(rule.get("maintien",false)): first.erase("pose")
  var reaction: Dictionary = end.duplicate(true)
  reaction.temps = minf(float(spec.duree),float(rule.get("duree_reaction",.8))+.2*rank)
  spec.acteurs[who] = [first,reaction,end]
  rank += 1
