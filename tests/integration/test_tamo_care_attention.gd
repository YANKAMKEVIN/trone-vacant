extends GutTest
## L’attention accompagne le contact réel puis revient au partenaire.
const Probe := preload("res://tests/helpers/skin_contact_probe.gd")
const Gap := preload("res://tests/helpers/skin_surface_gap.gd")
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
func after_each() -> void:
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced

func test_sika_watches_the_wound_during_care_then_the_partner_when_standing() -> void:
 for instant in [false,true]:
  Settings.values.switches["mouvements_reduits"]=instant
  var place:=await _place()
  ScenePerformance.play(place.story,"tamo_soin")
  var take:=place.get_node("Interpretation") as ScenePerformance
  if not instant:
   for tick in 360:
    await wait_physics_frames(1)
    if take.time>=3.4 or not take.playing:break
  take.set_process(false)
  await wait_physics_frames(6)
  var pose: PerformancePose=take.hero.pose
  var patient: PerformancePose=take.actors.tamo.pose
  var offset: Array=take.spec.objets.lueur_tamo[0].cible.decalage
  var wound: Vector3=patient.last_points.Spine2+Vector3(offset[0],offset[1],offset[2])
  var face:=FaceLife.of(take.hero.model)
  assert_true(pose.focus_point.is_finite(),"une cible réelle pendant le geste")
  assert_true(face.target.is_finite(),"les yeux accompagnent la tête")
  if pose.focus_point.is_finite():
   assert_lt(pose.focus_point.distance_to(wound),.025,"l’attention se porte sur la zone soignée")
   assert_lt(pose.last_gaze_error,30.,"la tête accompagne sans chercher à viser seule la plaie")
   assert_gt(pose.last_gaze_error,15.,"les yeux complètent le regard sans rapprocher les fronts")
  var skin:=Probe.new()
  skin.model=take.hero.model
  skin.region="Head"
  skin.model.skeleton.add_child(skin)
  var receiver:=Probe.new()
  receiver.model=take.actors.tamo.model
  receiver.model.skeleton.add_child(receiver)
  skin.requested=true
  receiver.requested=true
  await wait_physics_frames(4)
  var near: Vector3=patient.last_points.Head
  var triangles: Array=[]
  for triangle: Array in receiver.triangles:
   if (triangle[0] as Vector3).distance_to(near)<.22 and (triangle[0] as Vector3).y>near.y+.02:
    triangles.append(triangle)
  var crown: Array=[]
  var origin: Vector3=pose.last_points.Head
  for point: Vector3 in skin.points:
   if point.distance_to(origin)<.2 and point.y>origin.y+.02:crown.append(point)
  var samples: Array=[]
  for index in range(0,crown.size(),maxi(1,crown.size()/180)):
   samples.append(crown[index])
  var clearance:=INF
  for point: Vector3 in samples:
   for triangle: Array in triangles:
    clearance=minf(clearance,point.distance_to(Gap.closest(point,triangle[0],triangle[1],triangle[2])))
  assert_eq(skin.frame,receiver.frame,"deux surfaces de la même image")
  assert_gt(samples.size(),100,"échantillon borné du haut du visage, hors longues tresses")
  assert_gt(triangles.size(),100,"surface cible réellement présente")
  assert_lt(skin.rest_error,.001)
  assert_lt(receiver.rest_error,.001)
  assert_gt(clearance,.025,"les deux silhouettes de tête restent séparées")
  print("TAMO_HEAD_CLEARANCE ",instant," ",skin.points.size()," ",samples.size()," ",triangles.size()," ",clearance)
  print("TAMO_ATTENTION ",instant," ",pose.last_gaze_error," ",pose.focus_point)
  if not instant:
   take.settle()
   ScenePerformance.play(place.story,"tamo_relever")
   var recovery: ScenePerformance
   for node in place.get_children():
    if node is ScenePerformance and node.id=="tamo_relever":recovery=node
   recovery.set_process(false)
   recovery._apply(3.3)
   await wait_physics_frames(40)
   var target:=StagingCast.face_of(StagingCast.find(place,place.story.cast,"tamo"),1.48)
   assert_lt(recovery.hero.pose.focus_point.distance_to(target),.03,"le relevé retrouve le visage")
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
