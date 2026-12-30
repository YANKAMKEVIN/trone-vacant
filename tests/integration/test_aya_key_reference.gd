extends GutTest
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
const Closest=preload("res://tests/helpers/triangle_nearest.gd")
var names: Dictionary
var reduced: bool
var old_tier: String
var old_overrides: Dictionary
func before_each() -> void:
	old_tier=Graphics.tier;old_overrides=Graphics.overrides.duplicate(true)
	var tier:=OS.get_environment("TV_QA_TIER")
	if not tier.is_empty():Graphics.setup(tier)
	names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
	Settings.values.set_switch("mouvements_reduits",false)
func after_each() -> void:
	Graphics.tier=old_tier;Graphics.overrides=old_overrides
	HeroNames.flags=names;Settings.values.set_switch("mouvements_reduits",reduced)
func _place(resume_text: String="", size:Vector2i=Vector2i.ZERO) -> Place:
	var state:=Boot.debug_state("chapitre3_region")
	state.flags.merge({"ch3.etape":"bassin","recit.ch3_02_cle":true},true)
	state.position=Vector3(-45,0,-81);state.yaw=0
	if not resume_text.is_empty():
		var scene:=StoryCatalog.shared().scene("ch3_02_cle")
		for i in scene.steps.size():
			if str(scene.steps[i].get("texte","")).begins_with(resume_text):
				var saved:=StoryCheckpoint.capture(scene,i,true)
				saved.index=3 if resume_text.begins_with("C'est") else 5
				state.flags[StoryRunner.RESUME_FLAG]=saved;break
		var envelope:=SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(),8))
		assert_true(envelope.ok);state=GameState.from_dict(envelope.payload)
	ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
	var place:=Place.create(state);place.shots_enabled=false
	if size!=Vector2i.ZERO:
		var view:=SubViewport.new();view.size=size;view.own_world_3d=true;add_child_autofree(view);view.add_child(place)
	else:add_child_autofree(place)
	place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
	await wait_process_frames(6)
	if not resume_text.is_empty():
		place.shots_enabled=true;return place
	if place.story.runner!=null:place.story._end(false)
	place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch3_02_cle"),state.flags)
	place.shots_enabled=true
	return place
func _take(place: Place, key: String) -> ScenePerformance:
	ScenePerformance.play(place.story,key)
	for node:Node in place.get_children():
		if node is ScenePerformance and node.id==key:node.set_process(false);return node
	return null
func test_one_half_key_stays_owned_through_lift_hold_release_and_scene_end() -> void:
	var place:=await _place()
	var flags:=place.state.flags.duplicate(true)
	var party:=place.state.party.to_dict()
	place.player.set_physics_process(true)
	await ScenePerformance.play(place.story,"aya_cle_approche",true)
	assert_almost_eq(place.player.position.z,-85.,.001)
	var take:=_take(place,"aya_cle_soulever")
	take._apply(2.9);await wait_process_frames(5)
	var pendant:Node=take.objects.cle_sika_aya.node
	assert_true(pendant.item.is_visible_in_tree())
	assert_true(is_instance_valid(pendant.attachment))
	assert_eq(pendant.item.get_child_count(),3,"une seule moitié, sans reconstruction de la clé réunie")
	var holder_id:int=pendant.hand.get_instance_id()
	var attachment_id:int=pendant.attachment.get_instance_id()
	take.settle()
	take=_take(place,"aya_cle_reposer")
	take._apply(.8);await wait_process_frames(5)
	assert_eq(take.objects.cle_sika_aya.node,pendant)
	assert_eq(pendant.hand.get_instance_id(),holder_id)
	assert_eq(pendant.attachment.get_instance_id(),attachment_id)
	assert_true(pendant.item.is_visible_in_tree())
	take._apply(1.3);await wait_process_frames(3)
	assert_false(pendant.item.is_visible_in_tree())
	for strand:MeshInstance3D in pendant.strands:assert_false(strand.is_visible_in_tree())
	take.settle();await wait_process_frames(3)
	assert_true(place.player.is_physics_processing())
	assert_eq(place.state.party.to_dict(),party)
	var actual:=place.state.flags.duplicate(true);actual.erase(ScenePerformance.TABLEAU_FLAG)
	flags.erase(ScenePerformance.TABLEAU_FLAG);assert_eq(actual,flags)
	place.story._end(false);await wait_process_frames(4)
	assert_false(is_instance_id_valid(holder_id))
	assert_false(is_instance_id_valid(attachment_id))
	place.free();await wait_process_frames(3)

func test_old_saved_lines_restore_the_matching_tableau_including_reduced_motion() -> void:
	for reduced_motion:bool in [false,true]:
		Settings.values.set_switch("mouvements_reduits",reduced_motion)
		for text:String in ["C'est tout","(Elle sourit"]:
			var place:=await _place(text)
			if place.story.runner==null:place.story.play("ch3_02_cle")
			await wait_process_frames(6)
			assert_true(str(place.story.runner.current().get("texte","")).begins_with(text))
			assert_eq(place.story.staging.shot.get("plan"),"insert","la reprise conserve la caméra prévue, sans repli silencieux")
			assert_almost_eq(place.player.position.z,-85.,.001)
			var shown:=0
			for take:Node in place.get_children():
				if take is ScenePerformance and take.objects.has("cle_sika_aya"):
					if take.objects.cle_sika_aya.node.item.is_visible_in_tree():shown+=1
			assert_eq(shown,1 if text.begins_with("C'est") else 0)
			assert_eq(place.player.hero,"sika")
			assert_eq(place.state.flags["ch3.etape"],"bassin")
			place.story._end(false);place.free();await wait_process_frames(3)

func test_the_cord_is_supported_by_real_hand_skin_and_the_hand_does_not_cross_sika() -> void:
	var place:=await _place()
	await ScenePerformance.play(place.story,"aya_cle_approche",true)
	var take:=_take(place,"aya_cle_soulever")
	var hand:=Surface.new();hand.model=take.actors.mere_aya.model;hand.side="Right"
	hand.model.skeleton.add_child(hand)
	var torso:=Surface.new();torso.model=take.hero.model;torso.triangle_exclude=PackedStringArray(["Hand","Arm","Leg","Foot"])
	torso.model.skeleton.add_child(torso)
	for at:float in [1.7,2.1,2.6,3.8]:
		take._apply(at);await wait_process_frames(4)
		hand.requested=true;torso.requested=true;await wait_process_frames(3)
		var item:Node3D=take.objects.cle_sika_aya.node.item
		var grip:=item.global_transform*Vector3(-.006,.048,0)
		var nearest:=Closest.nearest(grip,Closest.build(hand.triangles),hand.triangles)
		print("AYA_CORD_SKIN ",at," distance ",sqrt(float(nearest.distance)))
		assert_gt(hand.triangles.size(),100)
		assert_lt(sqrt(float(nearest.distance)),.0035,"le cordon ne doit pas flotter entre les doigts")
		var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(hand,torso)
		assert_eq(int(crossings.crossings),0,"pas de doigts à travers le corps de l’enfant")
	take.settle();take=_take(place,"aya_cle_reposer")
	for probe:Node in [hand,torso]:probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
	for at:float in [0.,.4,.8,1.1,1.5,2.1,2.8]:
		take._apply(at);await wait_process_frames(4)
		hand.requested=true;torso.requested=true;await wait_process_frames(3)
		var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(hand,torso)
		assert_eq(int(crossings.crossings),0,"le retrait ne traverse pas l’enfant")
		var item:Node3D=take.objects.cle_sika_aya.node.item
		if item.is_visible_in_tree():
			var grip:=item.global_transform*Vector3(-.006,.048,0)
			var nearest:=Closest.nearest(grip,Closest.build(hand.triangles),hand.triangles)
			print("AYA_RELEASE_SKIN ",at," distance ",sqrt(float(nearest.distance)))
			assert_lt(sqrt(float(nearest.distance)),.0035,"la clé reste soutenue jusqu’à sa remise sous la tunique")
			var camera:Camera3D=take.camera
			var size:=Vector2(place.get_viewport().get_visible_rect().size)
			var crop:=size.y-CinemaBars.bar_height(size,UiTokens.size("cinema_rapport"))
			var top:=INF
			for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):
				var box:=mesh.mesh.get_aabb()
				for i in 8:top=minf(top,camera.unproject_position(mesh.to_global(box.get_endpoint(i))).y)
			assert_gte(top,crop,"la remise hors champ ne montre pas de disparition de l’accessoire")
	take.settle();place.story._end(false);place.free();await wait_process_frames(3)

func test_ayas_reply_and_the_key_remain_above_the_real_panel_in_two_formats() -> void:
	for size:Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
		for text:String in ["C'est tout","(Elle sourit"]:
			var place:=await _place(text,size)
			if place.story.runner==null:place.story.play("ch3_02_cle")
			await wait_process_frames(6);place.story.staging._process(1.)
			var body:=StagingCast.find(place,place.story.cast,"mere_aya")
			var skin:=Surface.new();skin.model=body.frame;skin.region="Head";body.skeleton.add_child(skin)
			skin.requested=true;await wait_process_frames(4)
			var camera:=place.get_viewport().get_camera_3d()
			var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF);var behind:=false
			for point:Vector3 in skin.points:
				behind=behind or camera.is_position_behind(point)
				var screen:=camera.unproject_position(point);low=low.min(screen);high=high.max(screen)
			var top:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))+12.
			var bottom:=place.story.panel.box.get_global_rect().position.y-12.
			assert_gt(skin.points.size(),30);assert_false(behind)
			assert_between(low.x,24.,float(size.x)-24.);assert_between(high.x,24.,float(size.x)-24.)
			assert_between(low.y,top,bottom);assert_between(high.y,top,bottom)
			if text.begins_with("C'est"):
				for take:Node in place.get_children():
					if not take is ScenePerformance or not take.objects.has("cle_sika_aya"):continue
					var key:Node3D=take.objects.cle_sika_aya.node.item
					for mesh:MeshInstance3D in key.find_children("*","MeshInstance3D",true,false):
						var box:=mesh.mesh.get_aabb()
						for i in 8:
							var point:=mesh.to_global(box.get_endpoint(i))
							assert_false(camera.is_position_behind(point))
							assert_between(camera.unproject_position(point).y,top,bottom,"la clé reste visible pendant l’avertissement")
			place.story._end(false);place.free();await wait_process_frames(3)
