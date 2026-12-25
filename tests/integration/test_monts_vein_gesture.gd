extends GutTest
## Le contact rendu avec la dalle précède le réveil, sur les deux cartes des Monts.
var previous_flags:Dictionary
func before_each() -> void: previous_flags=HeroNames.flags
func after_each() -> void: HeroNames.flags=previous_flags

func _place(room:String) -> Place:
 var state:=Boot.debug_state("chapitre1_region")
 state.place=room
 state.flags["ch1.etape"]="cercle"
 state.flags["recit.ch1_05_cercle"]=true
 state.flags["objet.demi_cle_aube"]=true
 var z:=-60.7 if room=="monts_region" else 1.3
 var layout:=RoomLayout.load_place(room)
 state.position=Vector3(.3,layout.ground_y(.3,z),z)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_physics_frames(4)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch1_05_veine"),state.flags)
 return place

func test_the_story_keeps_its_words_and_reveals_the_pulse_only_after_the_contact() -> void:
 var steps:=StoryCatalog.shared().scene("ch1_05_veine").steps
 assert_eq(steps[2].get("evenement"),"jeu_scene")
 assert_eq(steps[2].get("id"),"monts_veine")
 assert_true(steps[3].get("pose",{}).get("ch1.veine",false))
 assert_eq(steps[4].get("objet"),"veine")
 assert_eq(steps[5].get("texte"),"Il est chaud. Comme s'il respirait.")

func test_the_palm_touches_the_real_floor_in_both_spaces_without_stretching_the_arm() -> void:
 for room:String in ["cercle_rois","monts_region"]:
  var place:=await _place(room)
  ScenePerformance.play(place.story,"monts_veine")
  var take:=place.get_node("Interpretation") as ScenePerformance
  take.set_process(false)
  take._apply(4.8)
  await wait_process_frames(7)
  var pose:PerformancePose=take.hero.pose
  var target:Vector3=pose.contacts.Right.point
  var hand:=PerformanceReach.palm(place.player.model.skeleton,"RightHand")
  assert_lt((hand.center as Vector3).distance_to(target),.04,room+": contact réel de la paume")
  assert_gt((hand.basis as Basis).y.dot(Vector3.UP),.97,"le repère dorsal monte : la peau de la paume regarde la dalle")
  assert_lt(pose.last_foot_error,.01,"les pieds gardent le sol")
  assert_gt(pose.last_hip_drop,.15,"le bassin descend au lieu de tendre le bras depuis la station debout")
  assert_eq(take.hero.model,place.player.model)
  assert_false(place.state.flags.get("ch1.veine",false),"le récit garde la responsabilité du réveil")
  assert_gt(take.camera.global_position.y,place.layout.ground_y(take.camera.position.x,take.camera.position.z)+.1)
  var insert:=DialogueLens.insert_pose(place,DialogueCut.shared(),"veine",pose.last_face)
  assert_false(insert.is_empty(),"un vrai repère de la dalle, sans caméra de substitution")
  take.settle()
  await wait_process_frames(2)
  assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise),"monts_veine")
  place.story.scene_finished.emit("ch1_05_veine")
  await wait_process_frames(3)
  assert_true(place.player.is_physics_processing())
  assert_false(place.player.model.has_meta("garde_pose"))
  place.free()

func test_reduced_motion_restores_the_same_contact_without_a_camera_or_wait() -> void:
 var reduced:=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=true
 var place:=await _place("monts_region")
 ScenePerformance.play(place.story,"monts_veine")
 var take:=place.get_node("Interpretation") as ScenePerformance
 await wait_process_frames(6)
 assert_false(take.playing)
 assert_null(take.camera)
 var pose:PerformancePose=take.hero.pose
 assert_lt(float(pose.last_contact_error.get("Right",INF)),.04)
 place.free()
 Settings.values.switches["mouvements_reduits"]=reduced


func test_recovery_replaces_the_old_pose_in_the_same_frame_then_returns_control() -> void:
 var place:=await _place("monts_region")
 ScenePerformance.play(place.story,"monts_veine")
 var first:=place.get_node("Interpretation") as ScenePerformance
 first.settle()
 await wait_process_frames(4)
 var position_before:=place.player.position
 ScenePerformance.play(place.story,"monts_veine_relever")
 assert_false(is_instance_valid(first),"l’ancienne pose ne se réapplique pas pendant le redressement")
 var second:=place.get_node("Interpretation") as ScenePerformance
 second.set_process(false)
 second._apply(0.0)
 await wait_process_frames(4)
 var low:Vector3=second.hero.pose.last_points.Head
 second.settle()
 await wait_process_frames(5)
 var high:Vector3=second.hero.pose.last_points.Head
 assert_gt(high.y-low.y,.35,"redressement réel du corps")
 assert_lt(place.player.position.distance_to(position_before),.01,"pas de saut de position")
 assert_eq(place.player.model.skeleton.find_children("JeuCorps","",false,false).size(),1)
 place.story.scene_finished.emit("ch1_05_veine")
 await wait_process_frames(4)
 assert_true(place.player.is_physics_processing())
 place.free()


func test_the_circle_slab_meets_the_walkable_ground_instead_of_covering_the_feet() -> void:
 var place:=await _place("monts_region")
 var ground:=place.layout.ground_y(0,-62)
 var samples:Array[float]=[]
 for mesh:MeshInstance3D in place.find_children("*","MeshInstance3D",true,false):
  if str(mesh.name)!="corps_matiere" or mesh.mesh==null or mesh.global_position.distance_to(Vector3(0,ground,-62))>2:continue
  for surface in mesh.mesh.get_surface_count():
   var arrays:=mesh.mesh.surface_get_arrays(surface)
   var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
   var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
   for i in vertices.size():
    if Vector2(vertices[i].x,vertices[i].z).length()<.03 and absf(normals[i].y)>.99:
     samples.append((mesh.global_transform*vertices[i]).y-ground)
 assert_false(samples.is_empty(),"mesure du vrai dallage importé, pas seulement de sa position")
 for height:float in samples:assert_lt(absf(height),.025,"la dalle rejoint le terrain parcouru")
 place.free()


func test_the_awakened_halo_keeps_its_opacity_and_stays_below_the_shoes() -> void:
 var place:=await _place("monts_region")
 place.state.flags["ch1.veine"]=true
 var energy:=place.get_node("Energie") as RegionEnergy
 energy.awaken()
 energy._glow(true)
 var pools:=place.get_node("Lueurs/Seuils") as MeshInstance3D
 var material:=pools.material_override as StandardMaterial3D
 assert_almost_eq(material.albedo_color.a,1.0,.001,"l’éclat n’augmente pas aussi l’opacité du halo additif")
 var arrays:=pools.mesh.surface_get_arrays(0)
 var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
 var heights:Array[float]=[]
 for vertex:Vector3 in vertices:
  if Vector2(vertex.x,vertex.z+62).length()<.02:heights.append(vertex.y-44)
 assert_false(heights.is_empty())
 for height:float in heights:assert_between(height,.01,.02,"le halo reste juste au-dessus de la dalle et sous les chaussures")
 place.free()


func test_a_saved_contact_restores_the_actual_pose_without_replaying_the_take() -> void:
 var place:=await _place("monts_region")
 ScenePerformance.play(place.story,"monts_veine")
 (place.get_node("Interpretation") as ScenePerformance).settle()
 await wait_process_frames(4)
 var envelope:=SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8))
 assert_true(bool(envelope.ok))
 var saved:=GameState.from_dict(envelope.payload)
 place.free()
 HeroNames.flags=saved.flags
 var restored:=Place.create(saved)
 add_child_autofree(restored)
 restored.story.set_process(false)
 restored.story.set_physics_process(false)
 await wait_physics_frames(4)
 restored.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch1_05_veine"),saved.flags)
 ScenePerformance.restore(restored.story,"ch1_05_veine")
 await wait_process_frames(6)
 var take:=restored.get_node("Interpretation") as ScenePerformance
 assert_false(take.playing,"la sauvegarde retrouve le tableau sans rejouer le film")
 assert_null(take.camera)
 var pose:PerformancePose=take.hero.pose
 var palm:=PerformanceReach.palm(restored.player.model.skeleton,"RightHand")
 assert_lt((palm.center as Vector3).distance_to(pose.contacts.Right.point),.04)
 assert_lt(restored.player.position.distance_to(saved.position),.01)
 assert_eq(restored.player.model.skeleton.find_children("JeuCorps","",false,false).size(),1)
 restored.free()
