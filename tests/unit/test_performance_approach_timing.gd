extends GutTest
const Clock=preload("res://game/story/performance_approach_timing.gd")
func _spec() -> Dictionary:
 return {"duree":4.,"rythme_approche":{"dernier":1,"vitesse":1.5},"heros":{"sika":[{"temps":0.,"position":[0,0],"yaw":180},{"temps":1.,"position":[0,2],"yaw":180},{"temps":4.,"position":[0,2],"yaw":180}]},"acteurs":{"malade":[{"temps":0.},{"temps":3.}]},"plans":[{"duree":1.},{"duree":3.}],"objets":{"lueur":[{"temps":0.,"debut":1.5,"fin":3.,"fondu":.4}]}}
func test_walking_retimes_the_gesture_light_and_camera_together():
 var spec:=_spec();Clock.prepare(spec,spec.heros.sika)
 assert_almost_eq(float(spec.heros.sika[1].temps),2.,.0001,"pic de marche limité à la vitesse prévue")
 assert_almost_eq(float(spec.heros.sika[2].temps),5.,.0001)
 assert_almost_eq(float(spec.acteurs.malade[1].temps),4.,.0001)
 assert_almost_eq(float(spec.plans[0].duree),2.,.0001)
 assert_almost_eq(float(spec.plans[1].duree),3.,.0001)
 assert_almost_eq(float(spec.objets.lueur[0].debut),2.5,.0001)
 assert_almost_eq(float(spec.objets.lueur[0].fin),4.,.0001)
 assert_almost_eq(float(spec.objets.lueur[0].fondu),.4,.0001,"le fondu est une durée, pas un instant absolu")
 assert_almost_eq(float(spec.duree),5.,.0001)
func test_turns_use_the_shortest_angle_and_stationary_segments_do_not_wait():
 var spec:=_spec();spec.rythme_approche.rotation_deg_s=100.
 spec.heros.sika[0].yaw=170.;spec.heros.sika[1].yaw=-170.;spec.heros.sika[1].position=[0,0]
 Clock.prepare(spec,spec.heros.sika)
 assert_almost_eq(float(spec.heros.sika[1].temps),.3,.0001,"20 degrés au lieu de 340")
 spec=_spec();spec.heros.sika[1].position=[0,0];Clock.prepare(spec,spec.heros.sika)
 assert_almost_eq(float(spec.heros.sika[1].temps),.04,.0001)
func test_existing_or_invalid_tracks_remain_unchanged():
 for last:int in [-1,0,9]:
  var spec:=_spec();spec.rythme_approche.dernier=last;var before:=spec.duplicate(true)
  Clock.prepare(spec,spec.heros.sika);assert_eq(spec,before)
 var ordinary:=_spec();ordinary.erase("rythme_approche");var before:=ordinary.duplicate(true)
 Clock.prepare(ordinary,ordinary.heros.sika);assert_eq(ordinary,before)
 assert_almost_eq(Clock.at(ordinary,3.),3.,.0001)

func test_the_patients_eyes_follow_the_same_clock_as_the_healing_light():
 var spec:=_spec();spec.temoins={"patient":{"debut_yeux":2.,"duree_yeux":1.2},"ordinary":{"yeux_fermes":.8}}
 Clock.prepare(spec,spec.heros.sika)
 assert_almost_eq(float(spec.temoins.patient.debut_yeux),3.,.0001)
 assert_almost_eq(float(spec.temoins.patient.duree_yeux),1.2,.0001)
 assert_eq(spec.temoins.ordinary,{"yeux_fermes":.8})
