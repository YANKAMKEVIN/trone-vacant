extends GutTest
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
func before_each():
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
func _place()->Place:
 var state:=Boot.debug_state("chapitre9_region")
 state.flags["ch9.etape"]="embuscade";state.moment="nuit"
 state.position=Vector3(-97.4,1.4,73.9);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_08_embuscade"),state.flags)
 place.story.cast.refresh()
 return place
func _take(place:Place,key:String,restored:=false)->ScenePerformance:
 ScenePerformance.play(place.story,key,restored)
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id==key:return node
 return null
func test_push_touches_the_real_stern_before_the_canoe_moves():
 var place:=await _place();var take:=_take(place,"rive_pousse")
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var hull:=place.get_node("Salle/Batisses/pirogue_13") as Node3D
 var start:=hull.position
 var model:CharacterModel=take.actors.pa_eboa.model
 var probe=load("res://tests/helpers/skin_contact_probe.gd").new();probe.model=model;probe.side="Left"
 model.skeleton.add_child(probe)
 var rows:Array=[]
 var receiver=load("res://tests/helpers/skin_contact_probe.gd").new()
 for sample in 27:
  var at:float=sample*.125
  take._apply(at);probe.requested=true;await wait_process_frames(3)
  var triangles:Array=[]
  for mesh:MeshInstance3D in hull.find_children("*","MeshInstance3D",true,false):
   if not str(mesh.get_path()).contains("Piece"):continue
   var faces:=mesh.mesh.get_faces()
   for i in range(0,faces.size(),3):triangles.append([mesh.global_transform*faces[i],mesh.global_transform*faces[i+1],mesh.global_transform*faces[i+2]])
  var gap:=INF;var palm_gap:=INF
  var near=load("res://tests/helpers/triangle_nearest.gd");var search=near.build(triangles)
  for i in probe.points.size():
   var found:Dictionary=near.nearest(probe.points[i],search,triangles)
   gap=minf(gap,sqrt(float(found.distance)))
   if str(probe.groups[i]).ends_with("LeftHand"):palm_gap=minf(palm_gap,sqrt(float(found.distance)))
  receiver.triangles=triangles
  var crossings=load("res://tests/helpers/skin_intersections.gd").measure(probe,receiver)
  rows.append({"temps":at,"main":gap,"paume":palm_gap,"coque":str(hull.position),"croisements":crossings.crossings,"details":crossings.examples})
  assert_eq(int(crossings.crossings),0,"la vraie peau ne traverse pas la coque pendant approche et retrait")
  if at>=1.2 and at<=2.:assert_lte(palm_gap,.012,"la vraie peau de la paume touche la poupe")
  if at<=2.3:assert_true(hull.position.is_equal_approx(start),"la coque attend la poussée")
 take._apply(4.4);await wait_process_frames(3)
 assert_almost_eq(hull.position.z,start.z-.65,.001,"le même bateau part après le contact")
 var position:=hull.position
 take._apply(4.4);assert_true(hull.position.is_equal_approx(position),"la pose finale ne cumule pas les déplacements")
 FileAccess.open("/private/tmp/boat-contact-measures.json",FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 receiver.free();take.settle();place.free();await wait_process_frames(4)
func test_handoff_skip_and_reduced_keep_one_hull_and_restore_it():
 for mode:String in ["skip","reduced","restore"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduced"
  var place:=await _place();var hull:=place.get_node("Salle/Batisses/pirogue_13") as Node3D
  var original:=hull.transform;var party:=place.state.party.to_dict();var instance_id:=hull.get_instance_id()
  var wind:=hull.get_node("Vent") as WindMotion
  var wind_active:=wind.is_processing()
  var flags:Dictionary=place.state.flags.duplicate(true);flags.erase(ScenePerformance.TABLEAU_FLAG)
  var first:=_take(place,"rive_pousse",mode=="restore");first.settle()
  var paddle:Node3D=first.objects.pagaie.node
  assert_false(wind.is_processing(),"la surface de contact ne monte pas sous les doigts")
  var passenger:Vector3=first.actors.ekwalla.body.global_position-hull.global_position
  var second:=_take(place,"rive_ordre",mode=="restore");second.settle()
  await wait_process_frames(3)
  assert_eq(hull.get_instance_id(),instance_id,"aucune seconde coque")
  assert_eq(second.objects.pagaie.node,paddle,"la même pagaie suit les prises")
  assert_almost_eq(hull.position.z,original.origin.z-1.4,.001,"la prise suivante poursuit le départ")
  var final:=_take(place,"rive_perche",mode=="restore");final.settle();await wait_process_frames(3)
  assert_true((final.actors.ekwalla.body.global_position-hull.global_position).is_equal_approx(passenger),"le passager reste dans le même siège")
  var held:Vector3=final.actors.ekwalla.body.global_position
  final._apply(float(final.spec.duree))
  assert_true(final.actors.ekwalla.body.global_position.is_equal_approx(held),"aucun cumul du déplacement des passagers")
  assert_almost_eq(hull.position.z,original.origin.z-2.4,.001,"la chute conserve la dérive")
  assert_eq(place.state.party.to_dict(),party,"aucune statistique ni récompense changée")
  assert_eq(final.objects.pagaie.node,paddle,"la pagaie reste unique pendant la chute")
  var after:Dictionary=place.state.flags.duplicate(true);after.erase(ScenePerformance.TABLEAU_FLAG)
  assert_eq(after,flags,"aucune conséquence narrative ajoutée")
  final.queue_free();await wait_process_frames(4)
  assert_true(hull.transform.is_equal_approx(original),"le vrai décor est restauré après la dernière prise")
  assert_eq(wind.is_processing(),wind_active,"la flottaison retrouve son traitement initial")
  # Le mouvement normal peut avancer dès l’image suivant la restitution.
  assert_false(hull.has_meta("interpretation_decor_flottaison"),"aucune prise ne conserve la flottaison")
  place.free();await wait_process_frames(4)
