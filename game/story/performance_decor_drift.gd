extends Node
## Prolonge la dérive du vrai décor après la coupe, sans effet narratif.
var take:ScenePerformance
var boat:Node3D
var rule:Dictionary
var elapsed:float=0.
static func ensure(owner:ScenePerformance,body:Node3D,spec:Dictionary)->void:
 if not spec.has("derive_apres"):return
 if body.has_node("DeriveInterpretation"):return
 var drift=load("res://game/story/performance_decor_drift.gd").new()
 drift.name="DeriveInterpretation";drift.take=owner;drift.boat=body;drift.rule=spec.derive_apres
 body.add_child(drift)
 drift.set_process(not owner.instant and not Settings.values.switch("mouvements_reduits"))
 # Après le récit, une reprise retrouve le bateau éloigné, sans rejouer son départ.
 if owner.instant and StoryScene.holds(str(drift.rule.get("si_fin","")),owner.place.state.flags):
  drift.advance.call_deferred(float(drift.rule.duree))
func _process(delta:float)->void:
 if not is_instance_valid(take) or not is_instance_valid(boat):queue_free();return
 if int(boat.get_meta("interpretation_decor_proprietaire",0))!=take.get_instance_id():queue_free();return
 if take.playing or take.instant:return
 advance(delta)
func advance(delta:float)->void:
 if int(boat.get_meta("interpretation_decor_proprietaire",0))!=take.get_instance_id():return
 var step:=clampf(float(rule.duree)-elapsed,0.,delta)
 var v:Array=rule.vitesse
 boat.position+=Vector3(v[0],v[1],v[2])*step
 elapsed+=step
 if elapsed>=float(rule.duree):set_process(false)
