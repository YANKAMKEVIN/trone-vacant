extends GutTest
const Probe := preload("res://tests/helpers/skin_contact_probe.gd")
const Gap := preload("res://tests/helpers/skin_surface_gap.gd")
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
 previous_flags=HeroNames.flags
 previous_reduced=Settings.values.switch("mouvements_reduits")

func after_each() -> void:
 HeroNames.flags=previous_flags
 Settings.values.switches["mouvements_reduits"]=previous_reduced

func test_distance_to_a_triangle_handles_its_face_edges_and_degenerate_case() -> void:
 var a:=Vector3.ZERO
 var b:=Vector3.RIGHT
 var c:=Vector3.UP
 assert_lt(Gap.closest(Vector3(.25,.25,1),a,b,c).distance_to(Vector3(.25,.25,0)),.00001)
 assert_lt(Gap.closest(Vector3(1,1,1),a,b,c).distance_to(Vector3(.5,.5,0)),.00001)
 assert_lt(Gap.closest(Vector3(-1,0,1),a,b,c).distance_to(a),.00001)
 assert_lt(Gap.closest(Vector3.ONE,a,a,a).distance_to(a),.00001)

func test_the_real_palms_touch_the_clothing_without_burying_fingers_in_it() -> void:
 for reduced in [false,true]:
  Settings.values.switches["mouvements_reduits"]=reduced
  var place:=await _place()
  ScenePerformance.play(place.story,"tamo_soin")
  var take:=place.get_node("Interpretation") as ScenePerformance
  if not reduced:
   for frame in 360:
    await wait_physics_frames(1)
    if take.time>=3.4 or not take.playing:break
   assert_gte(take.time,3.3,"lecture automatique jusqu'au contact")
  take.set_process(false)
  var receiver:=Probe.new()
  receiver.model=take.actors.tamo.model
  receiver.model.skeleton.add_child(receiver)
  var hands: Array=[]
  for side: String in ["Left","Right"]:
   var hand:=Probe.new()
   hand.side=side
   hand.model=take.hero.model
   hand.model.skeleton.add_child(hand)
   hand.requested=true
   hands.append(hand)
  receiver.requested=true
  await wait_physics_frames(4)
  assert_true(take.objects.has("lueur_tamo"),"voie de soin débloquée dans ce parcours")
  if not reduced and take.objects.has("lueur_tamo"):
   var glow: Node3D=take.objects.lueur_tamo.node
   var light: OmniLight3D=glow.get_node("Lueur")
   var toward: Vector3=(take.camera.global_position-glow.global_position).normalized()
   assert_gt((light.global_position-glow.global_position).dot(toward),.02,"appoint du côté visible de la plaie")
  assert_lt(receiver.rest_error,.001,"repère de skinning du patient vérifié")
  assert_eq(receiver.missing_bindings,0)
  for hand: Node in hands:
   assert_eq(hand.frame,receiver.frame,"deux peaux échantillonnées sur la même image")
   assert_gt(hand.points.size(),100,"peau complète, pouce inclus")
   assert_lt(hand.rest_error,.001,"repère de skinning de la soigneuse vérifié")
   assert_eq(hand.missing_bindings,0)
   var binding: Dictionary=take.hero.pose.contacts[hand.side]
   var target: Vector3=take.hero.pose._target(binding)
   var normal: Vector3=(binding.normale as Vector3).normalized()
   var down: Vector3=(Vector3.DOWN-normal*Vector3.DOWN.dot(normal)).normalized()
   var palm:=PerformanceReach.palm(take.hero.model.skeleton,str(hand.side)+"Hand")
   assert_gt((palm.basis as Basis).z.dot(down),.98,"les doigts descendent le long des côtes")
   var gap:=Gap.measure(hand,receiver,target,binding.normale)
   assert_gt(gap.triangles,0)
   assert_lt(gap.palm_minimum,.012,str(hand.side)+": contact de peau, pas seulement IK")
   assert_gte(gap.palm_contacts,3,str(hand.side)+": une vraie petite surface de paume")
   assert_gte(gap.signed_minimum,-.003,str(hand.side)+": doigts et pouce hors du vêtement")
   print("TAMO_SKIN ",reduced," ",hand.side," ",JSON.stringify(gap))
  take.settle()
  place.story._end(false)
  place.free()
  await wait_process_frames(2)

func _place() -> Place:
 var state:=Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"]="vallee"
 state.flags["recit.ch10_03_tribut"]=true
 state.flags["deblocage.voie.soin"]=true
 state.flags["_chapters_done"]=MusicCues.finished_ids(state.flags)
 state.position=Vector3(112.5,0,50.5)
 state.position.y=RoomLayout.load_place(state.place).ground_y(112.5,50.5)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch10_03_tamo"),state.flags)
 return place
