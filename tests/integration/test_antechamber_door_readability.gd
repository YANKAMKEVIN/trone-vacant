extends GutTest
## Le départ du roi mène à une porte reconnaissable, cadrée avec la vraie dernière réplique.
const SCENE := "ch14_palais_02_antichambre"
var names: Dictionary

func before_each() -> void:
 names = HeroNames.flags

func after_each() -> void:
 HeroNames.flags = names

func _place(screen: Vector2i = Vector2i(1920,1080)) -> Place:
 var state := Boot.debug_state("chapitre14_palais_region")
 state.place = "antichambre_trone"
 state.flags["ch14.palais"] = "antichambre"
 state.position = RoomLayout.load_place(state.place).spawn
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))] = true
 var scene := StoryCatalog.shared().scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("objet","") == "essomba_dos":
   state.flags[StoryRunner.RESUME_FLAG] = StoryCheckpoint.capture(scene,i,true)
   break
 state.flags[ScenePerformance.TABLEAU_FLAG] = {"scene":SCENE,"prise":"antichambre_range"}
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var viewport := SubViewport.new()
 viewport.size = screen
 viewport.own_world_3d = true
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 add_child_autofree(viewport)
 var place := Place.create(state)
 viewport.add_child(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner == null:place.story.play(SCENE)
 await wait_process_frames(6)
 place.story.staging._process(1.0)  # Vérifier le cadre final ; le raccord en mouvement est revu nativement.
 return place

func test_the_door_and_the_king_share_the_actual_dialogue_frame() -> void:
 for screen: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var place := await _place(screen)
  var door := place.get_node_or_null("Salle/Objets/porte_trone") as Node3D
  assert_not_null(door,"la destination annoncée ne peut pas rester un mur nu")
  if door == null:return
  assert_gt(door.find_children("*","MeshInstance3D",true,false).size(),0)
  assert_true(door.is_visible_in_tree())
  var size: Vector3 = door.get_meta("size")
  assert_gt(size.y,3.0,"porte monumentale au-dessus des personnages")
  var camera := place.get_viewport().get_camera_3d()
  assert_not_null(camera)
  if camera == null:return
  var view := place.get_viewport().get_visible_rect()
  var band := CinemaBars.bar_height(view.size,UiTokens.size("cinema_rapport"))
  var safe := Rect2(view.position+Vector2(20,band+12),view.size-Vector2(40,2*(band+12)))
  var panel := place.story.panel.box.get_global_rect()

  for local: Vector3 in [Vector3(0,size.y,0),Vector3(-size.x*.35,size.y*.8,0),Vector3(size.x*.35,size.y*.8,0)]:
   var point := door.to_global(local)
   assert_false(camera.is_position_behind(point))
   var projected := camera.unproject_position(point)
   assert_true(safe.has_point(projected),"linteau et côtés lisibles")
   assert_false(panel.has_point(projected),"le vrai panneau ne masque pas la destination")
  var king := StagingCast.find(place,place.story.cast,"essomba")
  var head := camera.unproject_position(StagingCast.face_of(king,1.48))
  assert_true(safe.has_point(head))
  assert_false(panel.has_point(head))
  assert_true(str(place.story.runner.current().get("texte","")).contains("La salle du trône"))
  place.story._end(false)
  await wait_process_frames(3)


func test_the_existing_open_trigger_remains_reachable_after_the_last_line() -> void:
 var place := await _place()
 var party := place.state.party.to_dict()
 place.story._next()
 await wait_process_frames(3)
 assert_false(place.story.is_playing())
 assert_eq(place.state.flags.get("ch14.palais"),"porte")
 var triggers := place.story.triggers.filter(func(t: Dictionary) -> bool:return t.get("id","") == "porte_trone")
 assert_eq(triggers.size(),1)
 if triggers.size() == 1:
  var trigger: Dictionary = triggers[0]
  assert_true(place.story.available(trigger))
  var target := Vector3(trigger.position[0],0,trigger.position[1])
  place.player.set_physics_process(false)
  place.player.position = target+Vector3(0,0,1.0)
  await wait_physics_frames(2)
  assert_false(place.player.test_move(place.player.global_transform,Vector3(0,0,-1.0)),"aucune nouvelle collision sur OUVRIR")
 assert_eq(place.state.party.to_dict(),party,"ni équipe ni récompense changée par le décor")
