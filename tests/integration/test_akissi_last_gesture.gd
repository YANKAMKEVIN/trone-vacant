extends GutTest
## Le contact final ne remplace ni le roi tombé ni le héros agenouillé à la reprise.

func test_the_gesture_is_between_kames_last_words_and_the_silent_death_line() -> void:
 var scene:=StoryCatalog.shared().scene("ch14_palais_04_duel")
 var found:=-1
 for i in scene.steps.size():
  if scene.steps[i].get("id","")=="essomba_yeux_fermes":found=i
 assert_gt(found,0)
 if found<0:return
 assert_eq(str(scene.steps[found-1].get("dit","")),"kame")
 assert_true(str(scene.steps[found+1].get("texte","")).contains("Akissi lui ferme les yeux"))
 assert_lt(found,int(scene.labels.couronnement),"aucun mort ajouté au couronnement ou à l'exil")

func test_contact_and_closed_eyes_restore_over_the_existing_tableau() -> void:
 await _contact("restore")

func test_played_gesture_keeps_the_same_real_surface_contact() -> void:
 await _contact("played")

func test_skipped_gesture_keeps_the_same_real_surface_contact() -> void:
 await _contact("skipped")

func test_reduced_motion_keeps_the_same_real_surface_contact() -> void:
 await _contact("reduced")

func _contact(mode: String) -> void:
 var reduced:=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=mode=="reduced"
 var names:=HeroNames.flags
 var state:=Boot.debug_state("chapitre14_palais_region")
 state.place="salle_du_trone"
 state.flags["ch14.palais"]="duel"
 state.position=Vector3(-1.35,0,1)
 for trigger:Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_physics_frames(3)
 var story:=place.story
 story.runner=StoryRunner.new(story.catalog.scene("ch14_palais_04_duel"),state.flags)
 story.cast.refresh()
 place.player.set_physics_process(true)
 if mode=="restore":
  state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":story.runner.scene.id,"prise":"essomba_yeux_fermes"}
  ScenePerformance.restore(story,story.runner.scene.id)
 else:
  await ScenePerformance.play(story,"essomba_dernier_souffle",true)
  await ScenePerformance.play(story,"essomba_yeux_fermes",mode=="skipped")
 var takes:=place.get_children().filter(func(node:Node)->bool:return node is ScenePerformance)
 assert_eq(takes.size(),2,"le tableau du roi et de Kamé est restauré avant celui d'Akissi")
 var second:ScenePerformance
 for take:ScenePerformance in takes:
  if take.id=="essomba_yeux_fermes":second=take
 assert_not_null(second)
 if second!=null:
  assert_false(second.playing,"le tableau reste tenu après la fin")
  if mode=="restore":assert_null(second.camera)
  assert_true(place.player.model.has_meta("garde_pose"),"Kamé conserve son agenouillement")
  assert_eq(str(state.flags[ScenePerformance.TABLEAU_FLAG].prise),"essomba_yeux_fermes")
  var face:=FaceLife.of(StagingCast.find(place,story.cast,"essomba").frame)
  assert_eq(face.closed_lids,1.0,"les yeux restent fermés après le contact")
  face.advance(1.0/60.0)
  assert_gt(face.now.x,.99)
  await wait_process_frames(8)
  var pose:PerformancePose=second.actors.akissi.pose
  assert_lt(float(pose.last_contact_error.get("Left",INF)),.04,"la main atteint le visage sans allonger le bras")
  var eyes:=load("res://tests/helpers/skin_uv_probe.gd").new() as SkeletonModifier3D
  eyes.mesh=face.mesh
  var material:=face.mesh.get_surface_override_material(0) as ShaderMaterial
  var actual_skeleton:=face.mesh.get_node_or_null(face.mesh.skeleton)
  assert_eq(actual_skeleton,face.skeleton,"même squelette que le rendu")
  for side: String in ["oeil_g","oeil_d"]:
   var mark: Vector4=material.get_shader_parameter(side)
   eyes.uvs.append(Vector2((mark.x+mark.y)*.5,mark.z))
  var mouth: Vector4=material.get_shader_parameter("bouche")
  eyes.uvs.append(Vector2(mouth.x,mouth.z))
  face.skeleton.add_child(eyes)
  var hand:=load("res://tests/helpers/skin_contact_probe.gd").new() as SkeletonModifier3D
  hand.model=second.actors.akissi.model
  hand.side="Left"
  hand.model.skeleton.add_child(hand)
  var fingertips: Array=[]
  for finger: String in ["Index","Middle"]:
   var tip:=load("res://tests/helpers/skin_contact_probe.gd").new() as SkeletonModifier3D
   tip.model=second.actors.akissi.model
   tip.region="LeftHand"+finger+"3";tip.triangle_region=tip.region
   tip.model.skeleton.add_child(tip);tip.requested=true;fingertips.append(tip)
  eyes.requested=true
  hand.requested=true
  await wait_physics_frames(3)
  assert_eq(hand.frame,eyes.frame,"main et visage sur la même image")
  assert_eq(hand.missing_bindings,0)
  assert_lt(hand.rest_error,.001)
  assert_gt(hand.points.size(),100,"la peau réelle, pas l’origine du poignet")
  assert_eq(eyes.missing_bindings,0)
  assert_lt(eyes.rest_error,.001,"repère de déformation du vrai visage")
  assert_eq(eyes.points.size(),3)
  var valid: bool=eyes.points.size()==3 and (eyes.points[0] as Vector3).is_finite() and (eyes.points[1] as Vector3).is_finite()
  assert_true(valid,"les repères UV des deux yeux existent sur le visage HD")
  if valid:
   var middle: Vector3=(eyes.points[0]+eyes.points[1])*.5
   var normal: Vector3=(eyes.normals[0]+eyes.normals[1]).normalized()
   var along: Vector3=(eyes.points[2]-middle).normalized()
   along=(along-normal*normal.dot(along)).normalized()
   var binding: Dictionary=pose.contacts.Left
   var anchor: Vector3=pose._target(binding)-(binding.decalage as Vector3)
   var offset:=middle-anchor
   var geometry:=load("res://tests/helpers/skin_surface_gap.gd")
   var distances: Array=[]
   for eye: Vector3 in [eyes.points[0],eyes.points[1]]:
    var gap:=INF
    for triangle: Array in hand.triangles:
     gap=minf(gap,eye.distance_to(geometry.closest(eye,triangle[0],triangle[1],triangle[2])))
    distances.append(gap)
    assert_lt(gap,.03,"la peau reste à moins de 3 cm de chaque paupière peinte")
    print("AKISSI_EYE_SKIN ",gap," ",eye)
   for index in fingertips.size():
    var tip: Node=fingertips[index]
    assert_eq(tip.frame,eyes.frame,"pulpe et paupière sur la même image")
    assert_eq(tip.missing_bindings,0)
    assert_lt(tip.rest_error,.001)
    assert_gt(tip.points.size(),12,"la dernière phalange du vrai doigt existe")
    assert_gt(tip.triangles.size(),12,"vrais triangles distaux, pas un repère de solveur")
    var gap:=INF
    for triangle: Array in tip.triangles:
     gap=minf(gap,(eyes.points[index] as Vector3).distance_to(geometry.closest(eyes.points[index],triangle[0],triangle[1],triangle[2])))
    assert_lt(gap,.006,"chaque doigt touche sa propre paupière à moins de 6 mm")
    print("AKISSI_LID_FINGERTIP ",index," ",gap)
   var surface: Dictionary=geometry.measure(hand,eyes,middle,normal,eyes.triangle_normals)
   assert_gte(surface.signed_minimum,-.003,"pas de pénétration supérieure à 3 mm sur les sommets mesurés")
   assert_gte(surface.palm_minimum,.008,"la paume reste libre : ce sont les deux pulpes qui ferment les yeux")
   assert_lt(surface.palm_minimum,.06,"la main reste proche du front")
   print("AKISSI_FACE_SURFACE ",JSON.stringify(surface)," hand points ",hand.points.size())
   var dump:=OS.get_environment("TV_QA_CONTACT_DUMP")
   if not dump.is_empty():
    var span: Vector3=(eyes.points[1]-eyes.points[0]).normalized()
    FileAccess.open(dump,FileAccess.WRITE).store_string(JSON.stringify({"offset":[offset.x,offset.y,offset.z],"normal":[normal.x,normal.y,normal.z],"direction":[along.x,along.y,along.z],"span":[span.x,span.y,span.z],"middle":[middle.x,middle.y,middle.z],"anchor":[anchor.x,anchor.y,anchor.z],"eye_distances":distances,"surface":surface},"  "))
  assert_lt(pose.last_foot_error,.01,"les appuis sont conservés")
  second.settle()
  await wait_process_frames(4)
  assert_eq(face.closed_lids,1.0)
  for take:ScenePerformance in takes:take._scene_done(story.runner.scene.id)
  await wait_process_frames(2)
  assert_eq(face.closed_lids,0.0,"le verrou de paupières est nettoyé avec la scène")
  assert_true(place.player.is_physics_processing(),"le tableau hérité rend aussi le contrôle")
 place.free()
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced
