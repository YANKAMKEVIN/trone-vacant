extends GutTest
## La chute du Prix fort reste jouée à la reprise et ne passe pas dans les deux autres fins.

func test_the_skull_and_forearms_rest_above_the_floor_in_the_real_fallen_pose() -> void:
 var previous := HeroNames.flags
 var state := Boot.debug_state("chapitre14_palais_region")
 state.place = "salle_du_trone"
 state.flags["ch14.palais"] = "duel"
 state.position = Vector3(0,0,10)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_04_duel"),state.flags)
 ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
 await wait_process_frames(8)
 var take := place.get_node("Interpretation") as ScenePerformance
 var pose: PerformancePose = take.actors.essomba.pose
 var floor_y := place.layout.ground_y(-2.8,-.5)
 assert_gt((pose.last_points.Head as Vector3).y-floor_y,.1,"le centre du crâne ne peut pas être à 2 cm du sol")
 assert_lt((pose.last_points.Head as Vector3).y-floor_y,.3,"pas de tête en lévitation")
 for bone: String in ["LeftForeArm","RightForeArm","LeftHand","RightHand"]:
  assert_gt((pose.last_points[bone] as Vector3).y-floor_y,.035,bone+": épaisseur de peau hors du sol")
 for foot: String in ["LeftFoot","RightFoot"]:
  assert_lt(float(pose.last_points[foot].y)-floor_y,.18,"la jambe relâchée laisse le talon près du tapis")
 place.free()
 HeroNames.flags = previous

func test_death_take_is_only_on_the_price_branch_before_the_last_words() -> void:
 var scene:=StoryCatalog.shared().scene("ch14_palais_04_duel")
 var index:=-1
 for i in scene.steps.size():
  if scene.steps[i].get("id","")=="essomba_dernier_souffle":index=i
 assert_gt(index,0)
 if index<0:return
 assert_eq(str(scene.steps[index-2].get("groupe","")),"ch14_essomba_prix_fort")
 assert_true(str(scene.steps[index+1].get("texte","")).contains("Il glisse au pied"))
 assert_lt(index,int(scene.labels.couronnement),"les deux autres branches sautent ce tableau")

func test_saved_fall_restores_the_final_pose_without_a_second_film() -> void:
 var names:=HeroNames.flags
 var state:=Boot.debug_state("chapitre14_palais_region")
 state.place="salle_du_trone"
 state.flags["ch14.palais"]="duel"
 state.position=Vector3(0,0,10)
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
 state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":story.runner.scene.id,"prise":"essomba_dernier_souffle"}
 ScenePerformance.restore(story,story.runner.scene.id)
 var take:=place.get_node_or_null("Interpretation") as ScenePerformance
 assert_not_null(take)
 if take!=null:
  assert_false(take.playing,"la sauvegarde retrouve le corps sans rejouer la prise")
  assert_null(take.camera)
  assert_true(take.actors.has("essomba"))
  assert_false(take.hero.is_empty(),"Kamé joue le geste dans son propre corps")
  if not take.hero.is_empty():
   assert_eq(take.hero.model,place.player.model,"aucun double ajouté")
   assert_almost_eq(place.player.position.x,-1.55,.01,"s'approche du mourant")
   assert_almost_eq(place.player.position.z,.1,.01)
   assert_false(place.player.is_physics_processing(),"la prise garde les appuis pendant les dernières paroles")

  if take.actors.has("essomba"):
   var model:CharacterModel=take.actors.essomba.model
   assert_true(model.player.assigned_animation.ends_with("/"+CombatClips.clip_of("chute")))
   assert_false(model.player.is_playing(),"le dernier temps du clip reste tenu")
   var clip:=model.player.get_animation(model.player.assigned_animation)
   assert_almost_eq(model.player.current_animation_position,clip.length,.01,"la chute est achevée, pas figée en plein mouvement")
   await wait_process_frames(6)
   for bone:String in ["Hips","LeftFoot","RightFoot","LeftLeg","RightLeg"]:
    var point:Vector3=take.actors.essomba.pose.last_points[bone]
    for column:Array in place.layout.data.columns.positions:
     var gap:=Vector2(point.x-column[0],point.z-column[1])
     assert_gt(gap.length(),1.25,bone+": le corps ne pénètre pas le socle d'une colonne")
   var kneel:PerformancePose=take.hero.pose
   assert_gt(kneel.last_hip_drop,.2,"la flexion abaisse le bassin")
   assert_lt(kneel.last_foot_error,.01,"le pied d'appui ne s'enfonce pas")
   var foot:Vector3=kneel.last_points.LeftFoot
   var knee:Vector3=kneel.last_points.RightLeg
   assert_lt(absf(foot.y-knee.y),.18,"un genou rejoint le niveau du pied d'appui")
   var hero_face:=StagingCast.face_of(StagingCast.find(place,story.cast,"kame"),1.48)
   assert_lt(hero_face.y,1.4,"le héros reste baissé pendant sa réplique")
   var face:=StagingCast.face_of(StagingCast.find(place,story.cast,"essomba"),1.48)
   assert_lt(face.y,1.1,"le roi ne se relève pas pour prononcer ses derniers mots")
   story.staging._on_started(story.runner.scene.id)
   story.staging.reduced_motion=false
   story.staging.suspend_camera()
   story.staging._on_line({"dit":"essomba","texte":"Tu frappes comme lui.","plan":"rapproche","interlocuteur":"kame"})
   assert_eq(story.staging._glide,0.0,"la reprise coupe sur le mourant, sans glisser par le sol")
   assert_eq(story.staging.bodies.kame.pose.look_target,Vector3.INF,"pas de second regard ajouté sur l'interprétation de Kamé")
   var eye:Vector3=story.staging.shot.oeil
   assert_gt(eye.y,place.layout.ground_y(eye.x,eye.z)+.9,"la caméra filme le mourant depuis le dessus")
 place.free()
 HeroNames.flags=names


func test_skip_reduced_motion_and_full_take_agree_then_restore_control() -> void:
 var names:=HeroNames.flags
 var reduced:=Settings.values.switch("mouvements_reduits")
 for mode:String in ["passe","fin","reduit"]:
  var state:=Boot.debug_state("chapitre14_palais_region")
  state.place="salle_du_trone"
  state.flags["ch14.palais"]="duel"
  state.position=Vector3(0,0,10)
  for trigger:Dictionary in StoryCatalog.triggers(state.place):
   if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
  ChapterCards.mark_seen(state.flags)
  HeroNames.flags=state.flags
  var place:=Place.create(state)
  add_child_autofree(place)
  place.shots_enabled=true
  place.story.set_process(false)
  place.story.set_physics_process(false)
  await wait_physics_frames(3)
  place.story.runner=StoryRunner.new(place.story.catalog.scene("ch14_palais_04_duel"),state.flags)
  place.story.cast.refresh()
  place.player.set_physics_process(true)
  Settings.values.set_switch("mouvements_reduits",mode=="reduit")
  ScenePerformance.play(place.story,"essomba_dernier_souffle")
  var take:=place.get_node("Interpretation") as ScenePerformance
  take.set_process(false)
  if take.playing and take.actors.has("essomba"):
   take._apply(.01)
   var model:CharacterModel=take.actors.essomba.model
   var clip:=model.player.get_animation(model.player.assigned_animation)
   assert_almost_eq(model.player.current_animation_position,clip.length,.01,"le combat a déjà montré la chute : aucun second effondrement")
  if mode=="passe":
   var tap:=InputEventScreenTouch.new()
   tap.pressed=true
   take._unhandled_input(tap)
  elif mode=="fin":
   for i in 27:
    take._process(.2)
    await wait_process_frames(1)
    if i==23:
     var safe:=Rect2(Vector2(20,28),get_viewport().get_visible_rect().size-Vector2(40,56))
     for bone:String in ["Head","LeftFoot","RightLeg"]:
      var point:Vector3=take.hero.pose.last_points[bone]
      assert_true(safe.has_point(take.camera.unproject_position(point)),bone+": appuis et visage visibles pendant le geste")
  await wait_process_frames(8)
  assert_false(take.playing,mode+": le tableau est achevé")
  assert_eq(place.player.position,Vector3(-1.55,0,.1),mode+": même position finale")
  assert_eq(state.position,place.player.position,mode+": position sauvegardée")
  var kneel:PerformancePose=take.hero.pose
  assert_gt(kneel.last_hip_drop,.2,mode+": reste agenouillé")
  assert_lt(kneel.last_foot_error,.01,mode+": appuis conservés")
  assert_false(place.player.is_physics_processing(),mode+": ne se relève pas pendant les paroles")
  take._scene_done(place.story.runner.scene.id)
  await wait_process_frames(2)
  assert_true(place.player.is_physics_processing(),mode+": contrôle rendu à la fin du récit")
  assert_false(place.player.model.has_meta("garde_pose"),mode+": aucun verrou de pose conservé")
  place.free()
 HeroNames.flags=names
 Settings.values.set_switch("mouvements_reduits",reduced)


func test_akissi_covers_the_eyes_then_withdraws_before_the_body_is_removed() -> void:
 var names := HeroNames.flags
 var reduced := Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false
 var state := Boot.debug_state("chapitre14_palais_region")
 state.place = "salle_du_trone"
 state.flags["ch14.palais"] = "duel"
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 var scene := StoryCatalog.shared().scene("ch14_palais_04_duel")
 place.story.runner = StoryRunner.new(scene,state.flags)
 ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
 ScenePerformance.play(place.story,"essomba_yeux_fermes")
 var touch: ScenePerformance
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == "essomba_yeux_fermes": touch = node
 touch.set_process(false)
 var face:=touch.witnesses.essomba as FaceLife
 var eyes:=load("res://tests/helpers/skin_uv_probe.gd").new() as SkeletonModifier3D
 eyes.mesh=face.mesh
 var material:=face.mesh.get_surface_override_material(0) as ShaderMaterial
 for side: String in ["oeil_g","oeil_d"]:
  var mark: Vector4=material.get_shader_parameter(side)
  eyes.uvs.append(Vector2((mark.x+mark.y)*.5,mark.z))
 face.skeleton.add_child(eyes)
 for at: float in [2.4,3.6]:
  touch._apply(at)
  await wait_process_frames(7)
  var pose: PerformancePose = touch.actors.akissi.pose
  var palm := PerformanceReach.palm(touch.actors.akissi.model.skeleton,"LeftHand")
  eyes.requested=true
  await wait_physics_frames(3)
  var target := pose._target(pose.contacts.Left)
  assert_lt((palm.center as Vector3).distance_to(target),.025,"repère de contact")
  assert_eq(eyes.points.size(),2)
  if eyes.points.size()==2:
   var normal: Vector3=(eyes.normals[0]+eyes.normals[1]).normalized()
   var center: Vector3=(eyes.points[0]+eyes.points[1])*.5
   assert_gt((palm.basis as Basis).y.dot(normal),.97,"paume parallèle aux paupières réelles, pas au plan horizontal")
   var fingers: Vector3=((pose.last_fingers.Left_Index as Vector3)+(pose.last_fingers.Left_Middle as Vector3))*.5
   assert_lt(fingers.distance_to(center),.015,"les pulpes restent au-dessus des yeux peints ; le talon de paume reste dégagé")
  if at >= 3.6: assert_almost_eq((touch.witnesses.essomba as FaceLife).closed_lids,1.0,.01)
  else: assert_gt((touch.witnesses.essomba as FaceLife).closed_lids,.85,"fermeture en cours sous la main")
 touch.settle()
 var worst := 0.0
 for frame in 180:
  await wait_physics_frames(1)
  var held: PerformancePose = touch.actors.akissi.pose
  var palm := PerformanceReach.palm(touch.actors.akissi.model.skeleton,"LeftHand")
  worst = maxf(worst,(palm.center as Vector3).distance_to(held._target(held.contacts.Left)))
 assert_lt(worst,.025,"le contact tient aussi pendant la lecture, sur tout le cycle de repos")
 var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(),8)).payload)
 place.free()
 state = saved
 HeroNames.flags = state.flags
 place = Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(scene,state.flags)
 ScenePerformance.restore(place.story,scene.id)
 await wait_process_frames(8)
 var restored: ScenePerformance
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == "essomba_yeux_fermes": restored = node
 assert_not_null(restored)
 assert_lt(float(restored.actors.akissi.pose.last_contact_error.Left),.025,"reprise du contact sans rejouer le film")
 ScenePerformance.play(place.story,"essomba_recueillement")
 var withdrawal: ScenePerformance
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == "essomba_recueillement": withdrawal = node
 withdrawal.set_process(false)
 withdrawal._apply(1.3)
 await wait_process_frames(6)
 assert_eq(float(withdrawal.actors.akissi.pose.contact_weight),0.0,"retrait avant la transition")
 var king := StagingCast.find(place,place.story.cast,"essomba")
 assert_not_null(king.get("body"),"le corps reste présent pendant le retrait")
 var recovery_index := -1
 var death_index := -1
 for i in scene.steps.size():
  if scene.steps[i].get("id","") == "essomba_recueillement": recovery_index = i
  if scene.steps[i].get("pose",{}).get("ch14.essomba","") == "mort": death_index = i
 assert_gt(death_index,recovery_index,"le drapeau ne retire le corps qu'après le geste")
 withdrawal.settle()
 place.free()
 HeroNames.flags = names
 Settings.values.switches["mouvements_reduits"] = reduced
