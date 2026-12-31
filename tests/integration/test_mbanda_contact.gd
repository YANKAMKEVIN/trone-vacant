extends GutTest
const Fixture=preload("res://tests/helpers/mbanda_fixture.gd")
const SurfaceProbe=preload("res://tests/helpers/skin_contact_probe.gd")
const Closest=preload("res://tests/helpers/triangle_nearest.gd")
var tier:String
var overrides:Dictionary
var flags:Dictionary
var reduced:bool
func before_each():
 tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true)
 flags=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits");Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 Graphics.tier=tier;Graphics.overrides=overrides
 HeroNames.flags=flags;Settings.values.set_switch("mouvements_reduits",reduced)
func test_two_palms_reach_actual_forearm_skin_and_release_before_standing():
 var d:StoryDirector=await Fixture.create(self);d.play(Fixture.SCENE)
 var take:ScenePerformance=Fixture.find(d,Fixture.CARE);take.set_process(false)
 var pose:PerformancePose=take.hero.pose
 var probe=SurfaceProbe.new();probe.model=take.actors.patient_mbanda.model;probe.region="LeftForeArm";probe.triangle_region="LeftForeArm";probe.model.skeleton.add_child(probe)
 var frames:Array=take.spec.heros.sika
 var start:float=frames.filter(func(f:Dictionary)->bool:return f.get("pose","")=="soigne")[0].temps
 for t:float in [start,start+.5,start+1.,start+2.]:
  take._apply(t);await wait_process_frames(8);probe.requested=true;await wait_process_frames(3)
  assert_false(probe.triangles.is_empty())
  var nearest:=Closest.build(probe.triangles)
  for side:String in ["Left","Right"]:
   var palm:=PerformanceReach.palm(d.place.player.model.skeleton,side+"Hand")
   assert_lt(sqrt(float(Closest.nearest(palm.center,nearest,probe.triangles).distance)),.012,"la paume touche la peau")
   assert_lt(float(pose.last_contact_error.get(side,INF)),.012)
  for point:Vector3 in pose.last_ground_points:assert_gte(point.y,d.place.player.position.y-.012)
 var release:Dictionary=frames.filter(func(f:Dictionary)->bool:return f.get("pose","")=="agenouille").back()
 take._apply(float(release.temps));await wait_process_frames(5);assert_eq(pose.contact_weight,0.)
 take.settle();d._end(false)
func test_cloth_is_reached_before_ownership_changes_and_has_one_instance():
 var d:StoryDirector=await Fixture.create(self);d.play(Fixture.SCENE);Fixture.find(d,Fixture.CARE).settle();d._next()
 var take:ScenePerformance=Fixture.find(d,Fixture.CLOTH);take.set_process(false)
 for t:float in [4.3,4.8,5.19]:
  take._apply(t);await wait_process_frames(10)
  var item:Node3D=take.objects.linge_mbanda.node
  var marker:=item.find_child("PriseReception",true,false) as Node3D
  var palm:=PerformanceReach.palm(d.place.player.model.skeleton,"LeftHand")
  assert_lt((palm.center as Vector3).distance_to(marker.global_position),.015,"pas de saut pour masquer une main hors de portée")
 var item:Node3D=take.objects.linge_mbanda.node;var before:=item.global_transform
 take._apply(5.2);await wait_process_frames(3)
 assert_lt(item.global_position.distance_to(before.origin),.03,"transfert continu")
 assert_eq(str(item.get_meta("tissu_main",{}).get("hand","")),"LeftHand")
 var count:=0
 for node:Node in d.place.get_children():
  if node is ScenePerformance and node.objects.has("linge_mbanda"):count+=1
 assert_eq(count,1,"un seul vrai linge")
 take.settle();d._end(false)
func test_burn_patch_follows_light_and_detailed_skin_instead_of_floating():
 for graphics:String in ["moyen","haut"]:await _burn_patch_case(graphics)
func _burn_patch_case(graphics:String):
 Graphics.setup(graphics)
 var d:StoryDirector=await Fixture.create(self);d.play(Fixture.SCENE)
 var take:ScenePerformance=Fixture.find(d,Fixture.CARE);take.set_process(false);take._apply(0.)
 var probe=SurfaceProbe.new();probe.model=take.actors.patient_mbanda.model;probe.region="LeftForeArm";probe.triangle_region="LeftForeArm";probe.model.skeleton.add_child(probe)
 await wait_process_frames(8);probe.requested=true;await wait_process_frames(3)
 var nearest:=Closest.build(probe.triangles)
 var patch:Node3D=take.objects.brulure_mbanda.node
 var count:=0;var maximum:=0.
 for mesh:MeshInstance3D in patch.find_children("*","MeshInstance3D",true,false):
  var vertices:PackedVector3Array=mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  for v:Vector3 in vertices:
   var point:=mesh.to_global(v);var hit:=Closest.nearest(point,nearest,probe.triangles)
   var triangle:Array=probe.triangles[int(hit.index)]
   var normal:Vector3=((triangle[1] as Vector3)-(triangle[0] as Vector3)).cross((triangle[2] as Vector3)-(triangle[0] as Vector3)).normalized()
   if normal.y<0.:normal=-normal
   assert_gt((point-(hit.point as Vector3)).dot(normal),.0002,"la marque reste au-dessus de la peau, pas seulement près d'elle")
   maximum=maxf(maximum,sqrt(float(hit.distance)));count+=1
 assert_gt(count,50)
 assert_lt(maximum,.006,"la marque suit la peau sur toute sa surface")
 take.settle();d._end(false)
func test_an_arrival_from_the_opposite_side_does_not_cross_the_patient():
 var d:StoryDirector=await Fixture.create(self,Vector2(12.8,8.4));d.play(Fixture.SCENE)
 var take:ScenePerformance=Fixture.find(d,Fixture.CARE);take.set_process(false)
 var approach:float=take.spec.heros.sika.filter(func(f:Dictionary)->bool:return f.get("pose","")=="agenouille")[0].temps
 for i in 61:
  take._apply(approach*i/60.)
  var p:=d.place.player.position
  assert_false(p.x>11.1 and p.x<12.1 and p.z>8.2 and p.z<10.3,"la vraie position du héros contourne le corps")
 take.settle();d._end(false)
