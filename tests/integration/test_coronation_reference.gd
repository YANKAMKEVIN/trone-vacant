extends GutTest
## Le couronnement doit montrer les mains annoncées, puis le dernier lien au-dessus du panneau.
var names: Dictionary
var reduced: bool
var places: Array[Place] = []
func before_each() -> void:
	names = HeroNames.flags
	reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false
func after_each() -> void:
	for place in places:
		if is_instance_valid(place) and place.story.runner != null:place.story._end(false)
	await wait_process_frames(3)
	places.clear()
	HeroNames.flags = names
	Settings.values.switches["mouvements_reduits"] = reduced
const ID := "ch14_palais_06_couronnement"
func _place(saved: GameState = null, direct_runner: bool = true) -> Place:
	var state := saved if saved != null else Boot.debug_state("chapitre14_palais_couronnement")
	if saved == null:
		state.place = "capitale_region"
		state.flags["ch14.palais"] = "epilogue"
		state.flags["eclairage"] = "couronnement"
		state.flags["ch14.essomba"] = "exile"
		state.position = Vector3(0,0,-66)
	ChapterCards.mark_seen(state.flags)
	for trigger: Dictionary in StoryCatalog.triggers(state.place):
		if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	places.append(place)
	place.shots_enabled=false
	await wait_physics_frames(8)
	place.story.set_physics_process(false)
	if direct_runner:place.story.runner=StoryRunner.new(StoryCatalog.shared().scene(ID),state.flags)
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	ScenePerformance.play(place.story,key,true)
	await wait_physics_frames(8)
	for node in place.get_children():
		if node is ScenePerformance and node.id==key and not node.is_queued_for_deletion():return node
	return null

func test_the_first_reply_holds_the_real_hands_without_a_new_reward() -> void:
	var place := await _place()
	var party := place.state.party.to_dict()
	var take := await _take(place,"couronnement_premier_lien")
	assert_not_null(take)
	if take==null:return
	for frame in 20:
		await wait_physics_frames(1)
		assert_lt(float(take.actors.sika.pose.last_contact_error.get("Right",INF)),.015)
		assert_lt(float(take.hero.pose.last_contact_error.get("Left",INF)),.015)
	assert_true(place.state.party.to_dict()==party)
	assert_false(place.state.flags.get("chapitre14.fini",false))

func test_sekou_really_touches_the_shoulder_during_his_words() -> void:
	var place := await _place()
	var take := await _take(place,"couronnement_sekou_approche")
	assert_not_null(take)
	if take==null:return
	assert_true(take.actors.has("sekou"))
	if not take.actors.has("sekou"):return
	for frame in 20:
		await wait_physics_frames(1)
		assert_lt(float(take.actors.sekou.pose.last_contact_error.get("Left",INF)),.015,"paume sur la vraie épaule animée")

func test_the_final_hold_is_kept_for_the_last_words() -> void:
	var place := await _place()
	var take := await _take(place,"couronnement_mains")
	assert_not_null(take)
	if take==null:return
	assert_lt(float(take.actors.sika.pose.last_contact_error.get("Right",INF)),.015)
	assert_lt(float(take.hero.pose.last_contact_error.get("Left",INF)),.015)
	var shot: Dictionary = take.get_node("Reperes/mains").get_meta("camera_insert")
	for pose: PerformancePose in [take.hero.pose,take.actors.sika.pose]:
		assert_almost_eq(DialogueLens.panel_drop(shot,pose.last_face),0.,.001,"retour aux visages au-dessus du panneau")

func test_the_coronation_light_preserves_the_base_climate_and_game_rules() -> void:
	var normal := RoomLayout.load_place("capitale_region")
	var finale := RoomLayout.load_place("capitale_region","couronnement")
	var catalog := ClimateCatalog.shared()
	var before := PlaceClimate.conditions(catalog,normal.data.climat,{"moment":"soir"})
	var after := PlaceClimate.conditions(catalog,finale.data.climat,{"moment":"soir"})
	assert_lt(float(after.lumiere.energie),float(before.lumiere.energie))
	assert_ne(str(after.lumiere.soleil),str(before.lumiere.soleil))
	before.erase("lumiere")
	after.erase("lumiere")
	assert_true(before==after,"aucune règle météo ni saison changée")
	assert_true(RoomLayout.load_place("capitale_region","siege").data.climat==normal.data.climat)

func test_current_and_old_replies_reload_with_one_crown_and_the_held_hands() -> void:
	for old_take: bool in [false,true]:
		var place := await _place(null,false)
		place.story.play(ID)
		for guard in 12:
			await wait_process_frames(2)
			if place.story.runner.current().get("dit","")=="kame":break
			place.story._next()
		assert_eq(str(place.story.runner.current().get("dit","")),"kame")
		var words := str(place.story.runner.current().get("texte",""))
		var party := place.state.party.to_dict()
		if old_take:place.state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":ID,"prise":"couronnement_fete"}
		var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
		place.free()
		var loaded := await _place(saved,false)
		loaded.story.play(ID)
		await wait_physics_frames(8)
		assert_eq(str(loaded.story.runner.current().get("texte","")),words)
		var held: ScenePerformance
		for node in loaded.get_children():
			if node is ScenePerformance and node.id=="couronnement_premier_lien" and not node.is_queued_for_deletion():held=node
		assert_not_null(held,"l’ancienne réplique retrouve le nouveau geste, sans le rejouer")
		if held==null:continue
		assert_null(held.camera)
		assert_lt(float(held.actors.sika.pose.last_contact_error.get("Right",INF)),.015)
		assert_eq(loaded.find_children("Porte_couronne","BoneAttachment3D",true,false).size(),1)
		assert_true(loaded.state.party.to_dict()==party)

func test_reduced_motion_and_manual_skip_keep_the_final_hold_without_rewards() -> void:
	for small_motion: bool in [true,false]:
		Settings.values.switches["mouvements_reduits"] = small_motion
		var place := await _place()
		place.shots_enabled=true
		var party := place.state.party.to_dict()
		ScenePerformance.play(place.story,"couronnement_mains")
		var held: ScenePerformance
		for node in place.get_children():
			if node is ScenePerformance and node.id=="couronnement_mains":held=node
		assert_not_null(held)
		if held==null:continue
		if not small_motion:held.settle()
		await wait_physics_frames(8)
		assert_false(held.playing)
		assert_lt(float(held.actors.sika.pose.last_contact_error.get("Right",INF)),.015)
		assert_false(place.state.flags.get("chapitre14.fini",false))
		assert_true(place.state.party.to_dict()==party)

func test_sekous_approach_starts_with_his_head_and_supports_inside_the_frame() -> void:
	var place := await _place()
	place.shots_enabled=true
	ScenePerformance.play(place.story,"couronnement_sekou_approche")
	var take: ScenePerformance
	for node in place.get_children():
		if node is ScenePerformance and node.id=="couronnement_sekou_approche":take=node
	assert_not_null(take)
	if take==null:return
	take.set_process(false)
	take._apply(0.)
	await wait_process_frames(3)
	for bone: String in ["Head","LeftFoot","RightFoot"]:
		var point: Vector3 = take.actors.sekou.pose.last_points[bone]
		assert_false(take.camera.is_position_behind(point),bone)
		var uv := take.camera.unproject_position(point)/take.get_viewport().get_visible_rect().size
		assert_between(uv.x,.025,.975,bone+" horizontal")
		assert_between(uv.y,.025,.975,bone+" vertical")
	for at: float in [.6,1.2,1.8,2.4]:
		take._apply(at)
		await wait_process_frames(2)
		assert_lt(float(take.actors.sekou.pose.last_foot_error),.015,"appui pendant le pas, pas seulement au départ")
	take.settle()

func test_the_balcony_is_present_from_the_fete_and_transfers_without_duplication() -> void:
	var place := await _place()
	var party := place.state.party.to_dict()
	var opening := await _take(place,"couronnement_fete")
	assert_true(opening.objects.has("balcon"))
	if not opening.objects.has("balcon"):return
	var rail: Node3D = opening.objects.balcon.node
	var box := PropPlacer.bounds(rail)
	assert_gt(box.size.x,7.9,"balustrade ouverte sur la ville")
	assert_almost_eq(rail.global_position.y,place.layout.ground_y(0,-65.1),.01,"socle au sol")
	assert_gt(rail.global_position.z,place.player.global_position.z+1.,"garde-corps derrière le couple")
	assert_true(opening.objects.has("terrasse"))
	assert_true(opening.objects.has("galerie"))
	if not opening.objects.has("terrasse") or not opening.objects.has("galerie"):return
	var floor: Node3D = opening.objects.terrasse.node
	var gallery: Node3D = opening.objects.galerie.node
	var paving := PropPlacer.bounds(floor)
	assert_gt(paving.size.x,29.9)
	assert_false((place.get_node("Salle/Batisses/dallage_cour") as Node3D).visible,"ancien sol épais masqué pendant la cérémonie")
	assert_almost_eq(floor.global_position.y+paving.end.y,place.layout.ground_y(0,-67.5)+.004,.001,"dallage au niveau réel des pieds")
	var mosaic := floor.find_child("Mosaique",true,false) as MeshInstance3D
	assert_not_null(mosaic)
	if mosaic == null:return
	assert_almost_eq(mosaic.mesh.get_aabb().size.y,0.,.0001,"motif original aplani, sans marches sous les pieds")
	assert_true((mosaic.mesh.surface_get_material(0) as StandardMaterial3D).vertex_color_use_as_albedo,"couleurs de la mosaïque préservées")
	assert_gt(mosaic.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size(),400)
	assert_eq(floor.find_children("*","CollisionShape3D",true,false).size(),0,"aucune collision ajoutée à la scène")
	var joined := await _take(place,"couronnement_premier_lien")
	assert_eq(joined.objects.balcon.node,rail,"un seul garde-corps transféré")
	assert_false(opening.objects.has("balcon"))
	var finale := await _take(place,"couronnement_mains")
	assert_eq(finale.objects.balcon.node,rail)
	assert_eq(finale.objects.terrasse.node,floor,"un seul dallage transféré")
	assert_eq(finale.objects.galerie.node,gallery,"une seule galerie transférée")
	finale.free()
	await wait_process_frames(3)
	assert_true((place.get_node("Salle/Batisses/dallage_cour") as Node3D).visible,"ancien décor restauré après libération")
	assert_true(place.state.party.to_dict()==party)

func test_all_twins_holds_face_the_palms_with_fingers_in_the_same_direction() -> void:
	var place := await _place()
	for key: String in ["couronnement_premier_lien","couronnement_mains","couronnement_retrait_mains"]:
		var take := await _take(place,key)
		assert_not_null(take)
		if take == null:return
		if key == "couronnement_retrait_mains":
			take._apply(0.0)
			await wait_physics_frames(2)
		var a := PerformanceReach.palm(take.hero.model.skeleton,"LeftHand")
		var b := PerformanceReach.palm(take.actors.sika.model.skeleton,"RightHand")
		assert_lt((a.basis as Basis).y.dot((b.basis as Basis).y),-.98,"normales des paumes opposées")
		assert_gt((a.basis as Basis).z.dot((b.basis as Basis).z),.98,"doigts parallèles")
		assert_lt((a.center as Vector3).distance_to(b.center),.015,"contact conservé")

		if key == "couronnement_retrait_mains":
			take._apply(float(take.spec.duree))
			await wait_physics_frames(2)
			a = PerformanceReach.palm(take.hero.model.skeleton,"LeftHand")
			b = PerformanceReach.palm(take.actors.sika.model.skeleton,"RightHand")
			assert_gt((a.center as Vector3).distance_to(b.center),.05,"mains libérées à la fin du retrait")
