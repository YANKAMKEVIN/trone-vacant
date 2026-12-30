extends GutTest
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
const Lower=preload("res://tests/helpers/lower_body_surface_probe.gd")
const Closest=preload("res://tests/helpers/triangle_nearest.gd")
var names:Dictionary
var reduced:bool
var tier:String
var overrides:Dictionary
func before_each():
	names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
	tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true)
	if not OS.get_environment("TV_QA_TIER").is_empty():Graphics.setup(OS.get_environment("TV_QA_TIER"))
	Settings.values.set_switch("mouvements_reduits",false)
func after_each():
	HeroNames.flags=names;Settings.values.set_switch("mouvements_reduits",reduced)
	Graphics.tier=tier;Graphics.overrides=overrides
func _place(settled:bool=true) -> Place:
	var state:=Boot.debug_state("chapitre3_region");state.flags.merge({"ch3.etape":"gorge","deblocage.voie.soin":true},true)
	state.position=Vector3(-98,0,93);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
	var place:=Place.create(state);place.shots_enabled=false;add_child_autofree(place)
	place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
	await wait_process_frames(6)
	if place.story.runner!=null:place.story._end(false)
	place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),state.flags)
	if settled:await ScenePerformance.play(place.story,"gorge_dernier_chien",true)
	place.shots_enabled=true
	return place
func _take(place:Place,key:String) -> ScenePerformance:
	ScenePerformance.play(place.story,key)
	for node:Node in place.get_children():
		if node is ScenePerformance and node.id==key:node.set_process(false);return node
	return null
func _height(place:Place,point:Vector3) -> float:
	var p:=place.to_local(point)
	return p.y-place.layout.ground_y(p.x,p.z)
func test_the_whole_torso_and_both_feet_have_real_support() -> void:
	var place:=await _place()
	for key:String in ["gorge_soin_contact"]:
		var take:=_take(place,key)
		var body:=StagingCast.find(place,place.story.cast,"ndeye")
		var torso:=Surface.new();torso.model=body.model;torso.region="Spine";body.skeleton.add_child(torso)
		var legs:=Lower.new();legs.model=body.model;legs.place=place;body.skeleton.add_child(legs)
		for probe:Node in [torso,legs]:probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
		for at:float in ([8.4] if key=="gorge_dernier_chien" else [1.2,4.6,8.]):
			take._apply(at);await wait_process_frames(4)
			torso.requested=true;legs.requested=true;await wait_process_frames(3)
			var low:=INF
			for point:Vector3 in torso.points:low=minf(low,_height(place,point))
			assert_gt(torso.points.size(),100)
			assert_between(low,-.003,.015,"le dos et son équipement reposent sans traverser le sol")
			assert_eq(int(legs.result.missing_bindings),0);assert_lt(float(legs.result.rest_error),.001)
			assert_gte(float(legs.result.minimum),-.003)
			for side:String in ["Left","Right"]:
				assert_between(float(legs.result.group_minima["mixamorig_"+side+"Foot"]),-.003,.012,"talon soutenu")
				assert_between(float(legs.result.group_minima["mixamorig_"+side+"ToeBase"]),-.003,.012,"avant du pied détendu")
			print("NDEYE_LYING ",key," ",at," torse ",low," pieds ",legs.result.group_minima)
		take.settle()
	place.story._end(false);place.free();await wait_process_frames(3)
func test_the_free_hand_supports_the_occiput_without_crossing_the_head_or_floor() -> void:
	var place:=await _place();var take:=_take(place,"gorge_soin_contact")
	var body:=StagingCast.find(place,place.story.cast,"ndeye")
	var head:=Surface.new();head.model=body.model;head.region="Head";head.triangle_region="Head";body.skeleton.add_child(head)
	var hand:=Surface.new();hand.model=body.model;hand.side="Left";body.skeleton.add_child(hand)
	var limb:=Surface.new();limb.model=body.model;limb.region="Left";body.skeleton.add_child(limb)
	for at:float in [1.2,4.6,6.2,8.]:
		take._apply(at);await wait_process_frames(4)
		for probe:Node in [head,hand,limb]:probe.requested=true
		await wait_process_frames(3)
		var low:=Vector3(0,INF,0);var all_low:=INF;var hand_high:=-INF;var limb_low:=INF
		for point:Vector3 in head.points:
			if point.y<low.y:low=point
		for triangle:Array in head.triangles:
			for point:Vector3 in triangle:all_low=minf(all_low,point.y)
		for point:Vector3 in hand.points:hand_high=maxf(hand_high,point.y)
		for point:Vector3 in limb.points:limb_low=minf(limb_low,_height(place,point))
		var nearest:=Closest.nearest(low,Closest.build(hand.triangles),hand.triangles)
		var gap:=sqrt(float(nearest.distance))
		assert_gt(head.points.size(),100);assert_gt(hand.points.size(),100)
		assert_lt(gap,.008,"la nuque doit reposer réellement sur la main libre")
		assert_lte(hand_high-all_low,.003,"la main reste sous le crâne")
		assert_gte(limb_low,-.003,"bras et coude hors du terrain")
		print("NDEYE_OCCIPUT ",at," gap ",gap," separation ",hand_high-all_low," bras ",limb_low)
	take.settle();place.story._end(false);place.free();await wait_process_frames(3)

func test_fall_and_recovery_keep_the_visible_body_and_free_arm_above_the_terrain() -> void:
	for key:String in ["gorge_dernier_chien","gorge_premier_soin"]:
		var place:=await _place(key!="gorge_dernier_chien");var take:=_take(place,key)
		var body:=StagingCast.find(place,place.story.cast,"ndeye")
		var head:=Surface.new();head.model=body.model;head.region="Head";head.triangle_region="Head";body.skeleton.add_child(head)
		var probes:Array=[]
		for region:String in ["Spine","LeftArm","LeftForeArm","LeftHand"]:
			var probe:=Surface.new();probe.model=body.model;probe.region=region;probe.triangle_region=region;body.skeleton.add_child(probe);probes.append(probe)
		var times:Array=[3.3,3.46,3.62,3.8,3.95,4.05,4.15,4.3,4.5,4.65,4.75,4.85,4.95,5.05,5.15,5.25,8.4]
		if key=="gorge_premier_soin":times=[0.,.075,.15,.225,.3,.4,.5,.6,.8,1.,1.2,1.8,2.4,3.]
		for at:float in times:
			take._apply(at);await wait_process_frames(4)
			for probe:Node in probes:probe.requested=true
			head.requested=true
			await wait_process_frames(3)
			var report:Dictionary={}
			for probe:Node in probes:
				var minimum:=INF
				for point:Vector3 in probe.points:minimum=minf(minimum,_height(place,point))
				assert_gt(probe.points.size(),30)
				assert_gte(minimum,-.003,key+" "+str(at)+" "+str(probe.region)+" hors du terrain")
				report[probe.region]=minimum
			var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(probes[-1],head)
			assert_eq(int(crossings.crossings),0,"la main ne traverse pas la tête pendant son trajet")
			print("NDEYE_TRANSITION ",key," ",at," ",report)
		take.settle();place.story._end(false);place.free();await wait_process_frames(3)

func test_tano_never_steps_on_the_patients_free_hand() -> void:
	for key:String in ["gorge_dernier_chien","gorge_soin_contact","gorge_premier_soin"]:
		var place:=await _place(key!="gorge_dernier_chien");var take:=_take(place,key)
		var patient:=StagingCast.find(place,place.story.cast,"ndeye")
		var witness:=StagingCast.find(place,place.story.cast,"tano")
		var hand:=Surface.new();hand.model=patient.model;hand.side="Left";patient.skeleton.add_child(hand)
		var other:=Surface.new();other.model=witness.model;other.region="Foot";witness.skeleton.add_child(other)
		var times:Array=[3.95,4.4,4.65,4.7,4.85,5.,5.15,5.25,8.4]
		if key=="gorge_soin_contact":times=[1.2,8.]
		if key=="gorge_premier_soin":times=[0.,1.2,2.4,3.]
		for at:float in times:
			take._apply(at);await wait_process_frames(4)
			hand.requested=true;other.requested=true;await wait_process_frames(3)
			var tree:=Closest.build(other.triangles);var distance:=INF
			for point:Vector3 in hand.points:distance=minf(distance,sqrt(float(Closest.nearest(point,tree,other.triangles).distance)))
			assert_gt(hand.points.size(),100);assert_gt(other.triangles.size(),100)
			assert_gt(distance,.025,"Tano laisse une vraie marge autour de la main libre")
			assert_eq(int(preload("res://tests/helpers/skin_intersections.gd").measure(hand,other).crossings),0)
			print("NDEYE_TANO_CLEARANCE ",key," ",at," ",distance)
		take.settle();place.story._end(false);place.free();await wait_process_frames(3)
