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
 state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":story.runner.scene.id,"prise":"essomba_yeux_fermes"}
 ScenePerformance.restore(story,story.runner.scene.id)
 var takes:=place.get_children().filter(func(node:Node)->bool:return node is ScenePerformance)
 assert_eq(takes.size(),2,"le tableau du roi et de Kamé est restauré avant celui d'Akissi")
 var second:ScenePerformance
 for take:ScenePerformance in takes:
  if take.id=="essomba_yeux_fermes":second=take
 assert_not_null(second)
 if second!=null:
  assert_false(second.playing,"aucun film rejoué à la reprise")
  assert_null(second.camera)
  assert_true(place.player.model.has_meta("garde_pose"),"Kamé conserve son agenouillement")
  assert_eq(str(state.flags[ScenePerformance.TABLEAU_FLAG].prise),"essomba_yeux_fermes")
  var face:=FaceLife.of(StagingCast.find(place,story.cast,"essomba").frame)
  assert_eq(face.closed_lids,1.0,"les yeux restent fermés après le contact")
  face.advance(1.0/60.0)
  assert_gt(face.now.x,.99)
  second._apply(1.7)
  await wait_process_frames(8)
  var pose:PerformancePose=second.actors.akissi.pose
  assert_lt(float(pose.last_contact_error.get("Left",INF)),.04,"la main atteint le visage sans allonger le bras")
  assert_true(face._posed_space_valid,"repère de tête réellement publié après déformation")
  var eyelids:=face._posed_space.affine_inverse()*Vector3(0,.085,.085)
  assert_lt((pose.last_points.LeftHand as Vector3).distance_to(eyelids),.04,"la paume atteint les paupières, pas seulement la nuque")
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
