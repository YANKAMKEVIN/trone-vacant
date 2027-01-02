extends RefCounted
## Une chute optative part du vrai accessoire tenu ; les reprises tardives restent au tableau final.
static func start(entry:Dictionary,phase:Dictionary,before:Transform3D,had_world:bool,at:float):
 var duration:=maxf(0.,float(phase.get("chute_duree",0.)))
 var elapsed:=at-float(phase.temps)
 if not had_world or duration<=0. or elapsed>=duration:return
 var item:Node3D=entry.node
 entry.chute={"depart":before,"arrivee":item.global_transform,"debut":float(phase.temps),"duree":duration}
 update(entry,at)
static func update(entry:Dictionary,at:float):
 if not entry.has("chute"):return
 var fall:Dictionary=entry.chute;var item:Node3D=entry.node
 var u:=clampf((at-float(fall.debut))/float(fall.duree),0.,1.)
 var before:Transform3D=fall.depart;var after:Transform3D=fall.arrivee
 var result:=before.interpolate_with(after,u)
 result.origin=before.origin.lerp(after.origin,u)
 result.origin.y=lerpf(before.origin.y,after.origin.y,u*u)
 item.global_transform=result
 if u>=1.:entry.erase("chute")
