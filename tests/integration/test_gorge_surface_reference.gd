extends GutTest
## Le premier soin garde la surprise de Sika, avec des appuis mesurés sur les vrais maillages.
const Lower := preload("res://tests/helpers/lower_body_surface_probe.gd")
const Feet := preload("res://tests/helpers/foot_support_probe.gd")
const Support=preload("res://tests/helpers/neck_support_surface.gd")
const Surface := preload("res://tests/helpers/skin_contact_probe.gd")
var names: Dictionary
var reduced: bool
var old_tier: String
var old_overrides: Dictionary
func before_each() -> void:
 old_tier=Graphics.tier;old_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each() -> void:
 Graphics.tier=old_tier;Graphics.overrides=old_overrides
 HeroNames.flags=names;Settings.values.switches["mouvements_reduits"]=reduced
func _place() -> Place:
 var state:=Boot.debug_state("chapitre3_region")
 state.flags["ch3.etape"]="gorge";state.flags["deblocage.voie.soin"]=true
 state.position=Vector3(-98,0,93);state.position.y=RoomLayout.load_place(state.place).ground_y(-98,93)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);add_child_autofree(place);place.shots_enabled=true
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),state.flags)
 await ScenePerformance.play(place.story,"gorge_dernier_chien",true)
 return place
func _take(place: Place,id: String) -> ScenePerformance:
 ScenePerformance.play(place.story,id)
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id==id:child.set_process(false);return child
 return null
func test_real_kneeling_soles_and_skull_are_supported_without_cloth_under_the_floor() -> void:
 var place:=await _place();var take:=_take(place,"gorge_soin_contact")
 print("GORGE_MODELS ",take.hero.model.model_path," ",take.actors.ndeye.model.model_path)
 var robe:=Lower.new();robe.model=take.hero.model;robe.place=place;take.hero.model.skeleton.add_child(robe)
 var feet:=Feet.new();feet.model=take.hero.model;feet.place=place
 feet.texture_path="res://assets/personnages/alma/alma_0.jpg";take.hero.model.skeleton.add_child(feet)
 var legs:=Lower.new();legs.model=take.actors.ndeye.model;legs.place=place;take.actors.ndeye.model.skeleton.add_child(legs)
 var head:=Surface.new();head.model=take.actors.ndeye.model;head.region="Head";head.triangle_region="Head";take.actors.ndeye.model.skeleton.add_child(head)
 var hand:=Surface.new();hand.model=take.actors.ndeye.model;hand.side="Left";take.actors.ndeye.model.skeleton.add_child(hand)
 var rows: Array=[]
 for phase: String in ["contact","retrait"]:
  var times: Array=[4.6,5.3,6.2,8.]
  if phase=="retrait":
   take.settle();take=_take(place,"gorge_premier_soin")
   for probe: Node in [robe,feet,head,legs,hand]:probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
   times=[.1,.6,1.2,2.4,3.3,4.8]
  for at: float in times:
   take._apply(at);await wait_process_frames(3)
   robe.requested=true;feet.requested=true;head.requested=true;legs.requested=true;hand.requested=true
   for frame in 8:
    await wait_process_frames(1)
    if not robe.requested and not feet.requested and not head.requested and not legs.requested:break
   assert_false(robe.requested);assert_false(feet.requested);assert_false(head.requested)
   assert_gte(float(legs.result.minimum),-.003,"vraies jambes du patient hors terrain")
   assert_gt(int(robe.result.vertices),100)
   assert_lt(float(robe.result.rest_error),.001)
   assert_gte(float(robe.result.minimum),-.003,"tissu et jambes hors terrain "+phase+" "+str(at))
   assert_eq(str(feet.result.error),"")
   for side: String in ["Left","Right"]:
    assert_gt(int(feet.result.sides[side].vertices),20)
    assert_between(float(feet.result.sides[side].minimum),-.003,.025,"vraie semelle en appui "+phase+" "+str(at))
   var skull:=INF
   for point: Vector3 in head.points:
    var local:=place.to_local(point);skull=minf(skull,local.y-place.layout.ground_y(local.x,local.z))
   if phase=="contact":
    # La main libre remplace désormais le terrain sous la nuque : contrôler le vrai contact.
    var support:=Support.measure(head,hand)
    assert_lt(float(support.surface),.008,"nuque réellement soutenue par la surface de la main")
    assert_lte(float(support.hauteur_main),.003,"main sous le crâne")
    assert_eq(int(support.croisements),0,"aucune traversée réelle de la nuque")
    print("GORGE_NECK_SUPPORT ",at," ",JSON.stringify(support))
   rows.append({"phase":phase,"time":at,"robe":robe.result.duplicate(true),"feet":feet.result.duplicate(true),"skull_minimum":skull,"patient_legs":legs.result.duplicate(true)})
 print("GORGE_SURFACE_REFERENCE ",JSON.stringify(rows))
 var path:=OS.get_environment("TV_QA_GORGE_SURFACES")
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)

func test_tanos_palms_rest_on_his_own_legs_instead_of_hanging_over_the_patient() -> void:
 var place:=await _place();var take:=_take(place,"gorge_soin_contact")
 var model: CharacterModel=take.actors.tano.model
 var probes: Dictionary={}
 for side: String in ["Left","Right"]:
  var hand:=Surface.new();hand.model=model;hand.side=side;model.skeleton.add_child(hand)
  var leg:=Surface.new();leg.model=model;leg.region="LeftLeg" if side=="Left" else "RightUpLeg"
  leg.triangle_exclude=PackedStringArray(["Hand","Arm"]);model.skeleton.add_child(leg)
  probes[side]={"hand":hand,"leg":leg}
 var reports: Array=[]
 for at: float in [5.3,6.6,8.]:
  take._apply(at);await wait_process_frames(3)
  for side: String in probes:
   probes[side].hand.requested=true;probes[side].leg.requested=true
  await wait_process_frames(3)
  var pose: PerformancePose=take.actors.tano.pose
  for side: String in probes:
   var hand: Node=probes[side].hand;var leg: Node=probes[side].leg
   assert_eq(hand.frame,leg.frame);assert_gt(hand.points.size(),30);assert_gt(leg.triangles.size(),30)
   assert_true(pose.contacts.has(side),"contact de soutien explicite")
   if not pose.contacts.has(side):continue
   var report:=preload("res://tests/helpers/skin_surface_gap.gd").measure(hand,leg,pose._target(pose.contacts[side]),pose.contacts[side].normale,[],.6)
   report.intersections=preload("res://tests/helpers/skin_intersections.gd").measure(hand,leg)
   reports.append({"time":at,"side":side,"surface":report,"bone_error":pose.last_contact_error[side]})
   assert_lt(float(report.palm_minimum),.02,"vraie paume posée sur le genou ou la cuisse")
   assert_gte(float(report.contact_signed_minimum),-.003,"main du côté extérieur de la surface de contact")
   assert_eq(int(report.intersections.crossings),0,"aucune arête des doigts dans le corps")
 print("TANO_PALM_SURFACES ",JSON.stringify(reports))
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)

func test_the_neck_support_remains_real_through_one_complete_breath():
 var place:=await _place();var take:=_take(place,"gorge_soin_contact")
 var model:CharacterModel=take.actors.ndeye.model
 var head:=Surface.new();head.model=model;head.region="Head";head.triangle_region="Head";model.skeleton.add_child(head)
 var hand:=Surface.new();hand.model=model;hand.side="Left";model.skeleton.add_child(hand)
 var rows:Array=[]
 for index in 29:
  var clock:float=index*.1
  take._apply(5.3);take.actors.ndeye.pose.clock=clock
  await wait_process_frames(2);head.requested=true;hand.requested=true;await wait_process_frames(2)
  var support:=Support.measure(head,hand);support.clock=clock;rows.append(support)
  assert_lt(float(support.surface),.008,"même marge sur toute la respiration")
  assert_lte(float(support.hauteur_main),.003,"la main reste sous la nuque")
  assert_eq(int(support.croisements),0,"aucune traversée de peau")
 var path:=OS.get_environment("TV_QA_GORGE_NECK_REPORT")
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
