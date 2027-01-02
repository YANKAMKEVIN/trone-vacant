extends GutTest
const Fixture=preload("res://tests/helpers/apprenti_fixture.gd")
const SurfaceProbe=preload("res://tests/helpers/skin_contact_probe.gd")
const Closest=preload("res://tests/helpers/triangle_nearest.gd")
var flags:Dictionary
var reduced:bool
func before_each():
 flags=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits");Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=flags;Settings.values.set_switch("mouvements_reduits",reduced);await wait_physics_frames(4)
func _end(d:StoryDirector):
 if d.runner!=null:d._end(false)
 d.place.queue_free();await wait_physics_frames(4)
func test_herb_absent_does_not_play_or_award_care():
 var d:=await Fixture.create(self,false);var party:=d.host.state.party.to_dict();d.play(Fixture.SCENE)
 assert_null(Fixture.take(d));assert_false(str(d.runner.current().get("texte","")).contains("ne brûle plus"))
 assert_ne(d.host.state.flags.get("ch7.main",""),"finie");assert_eq(d.host.state.party.to_dict(),party);await _end(d)
func test_measured_finger_pads_press_the_herb_before_reward():
 var d:=await Fixture.create(self);var party:=d.host.state.party.to_dict();d.play(Fixture.SCENE)
 var take:=Fixture.take(d);assert_not_null(take)
 if take==null:await _end(d);return
 take.set_process(false);take.time=4.5;take._process(0.)
 await wait_process_frames(8)
 assert_true(d._waiting_event);assert_true(bool(d.host.state.flags.get("objet.herbe_cendre",false)))
 assert_ne(d.host.state.flags.get("ch7.main",""),"finie");assert_eq(d.host.state.party.to_dict(),party)
 var patient:=PerformanceReach.palm(take.actors.apprenti.model.skeleton,"LeftHand")
 var pads:Dictionary=take.actors.abena.pose.last_fingers
 for finger:String in ["Index","Middle"]:
  assert_true(pads.has("Right_"+finger),"une vraie pulpe mesurée pour "+finger)
  if not pads.has("Right_"+finger):continue
  var pad:Vector3=pads["Right_"+finger]
  var target:Vector3=take.actors.abena.pose.contacts.Right.doigts[finger].point
  print("APPRENTI_PAD ",finger," ",pad," -> ",target)
  assert_lt(pad.distance_to(target),.008,"la pulpe rejoint l'herbe")
  assert_gt(pad.y-(patient.center as Vector3).y,.002,"pas de doigt sous la peau blessée")
  assert_lt(pad.distance_to(patient.center),.045,"la pression reste dans la paume offerte")
 for who:String in ["apprenti","abena"]:
  var pose:PerformancePose=take.actors[who].pose
  assert_lt(float(pose.last_contact_error.values()[0]),.005,"bras à portée sans allonger les os")
  assert_lt(pose.last_foot_error,.002,"appuis conservés")
 for who:String in ["apprenti","abena"]:
  var probe=SurfaceProbe.new();probe.model=take.actors[who].model;probe.region="LeftHand" if who=="apprenti" else "RightHand";probe.triangle_region=probe.region
  probe.model.skeleton.add_child(probe);probe.requested=true
  await wait_process_frames(3)
  var hand:=PerformanceReach.palm(probe.model.skeleton,probe.region)
  assert_gt(probe.triangles.size(),100,"la mesure porte sur le maillage réellement déformé")
  var distance:=sqrt(float(Closest.nearest(hand.center,Closest.build(probe.triangles),probe.triangles).distance))
  assert_lt(distance,.006,"le repère de paume est sur la vraie peau de "+who)
  if who=="abena":
   for finger:String in ["Index","Middle"]:
    var pad:Vector3=take.actors.abena.pose.last_fingers["Right_"+finger]
    assert_lt(sqrt(float(Closest.nearest(pad,Closest.build(probe.triangles),probe.triangles).distance)),.003,"la pulpe correspond à la vraie peau du doigt")
 assert_eq(take.objects.size(),1)
 var leaf:Node3D=take.objects.herbe_apprenti.node
 assert_true(leaf.is_visible_in_tree())
 assert_lt(leaf.global_position.distance_to(patient.center),.025,"le vrai objet repose dans la paume offerte")
 var leaf_triangles:=_leaf_triangles(leaf);var leaf_tree:=Closest.build(leaf_triangles)
 for finger:String in ["Index","Middle"]:
  var pad:Vector3=take.actors.abena.pose.last_fingers["Right_"+finger]
  var gap:=sqrt(float(Closest.nearest(pad,leaf_tree,leaf_triangles).distance))
  print("APPRENTI_HERBE ",finger," ",gap)
  assert_lt(gap,.004,"la pulpe touche la vraie géométrie des feuilles")
 take._apply(3.0);await wait_process_frames(3)
 var before:=leaf.global_transform
 take._apply(4.5);await wait_process_frames(3)
 assert_eq(take.objects.herbe_apprenti.node,leaf,"une seule touffe reste dans la main blessée")
 assert_lt(leaf.global_position.distance_to(before.origin),.008,"pas de saut de l'herbe pendant la pression")
 assert_gt(leaf.global_basis.orthonormalized().y.dot(before.basis.orthonormalized().y),.95,"les feuilles ne se retournent pas pendant la pression")
 take.settle();await wait_process_frames(3)
 assert_eq(d.runner.current().dit,"apprenti")
 d._next();await wait_process_frames(3)
 assert_eq(d.host.state.flags.get("ch7.main",""),"finie");assert_false(bool(d.host.state.flags.get("objet.herbe_cendre",true)))
 await _end(d)
func test_skip_and_reduced_keep_caption_and_same_rewards_once():
 for mode:String in ["skip","reduced"]:
  Settings.values.set_switch("mouvements_reduits",mode=="reduced")
  var d:=await Fixture.create(self);d.play(Fixture.SCENE)
  if mode=="skip":Fixture.take(d).settle()
  await wait_process_frames(2)
  assert_true(str(d.runner.current().texte).begins_with("(Abena presse"))
  d._next();await wait_process_frames(2)
  assert_eq(d.host.state.flags.get("ch7.main",""),"finie")
  var party:=d.host.state.party.to_dict();d._next();assert_eq(d.host.state.party.to_dict(),party)
  await _end(d)

func test_2d_and_legacy_keep_their_caption_and_rewards():
 for legacy:bool in [false,true]:
  var d:=await Fixture.create(self)
  if legacy:d.place.layout.id="sombe"
  else:
   var host:=StoryHost.new();host.state=d.host.state;d.host=host
  d.play(Fixture.SCENE)
  assert_null(Fixture.take(d));assert_true(str(d.runner.current().texte).begins_with("(Abena presse"))
  var before:=d.host.state.party.to_dict();d._next();await wait_process_frames(16)
  var after:=d.host.state.party.to_dict()
  assert_eq(int(after.cauris)-int(before.cauris),80)
  assert_eq(int(after.sac.get("remede",0))-int(before.sac.get("remede",0)),2)
  assert_eq(d.host.state.flags.get("ch7.main",""),"finie")
  await _end(d)
func test_old_caption_checkpoint_does_not_replay_the_new_take():
 var d:=await Fixture.create(self)
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":Fixture.SCENE,"index":2,"genre":"dit","cinematique":true,"ancre":"9a3d2106a798227faef573d61537158eb996cf4226a86c9b4dd52068c8abdef4:1","suivante":"2ecd64626b3c897bc62515667af13ad97f6f7cfbf55e4e4365aed8c98ab8937b:1","apres_evenement":false}
 d.play(Fixture.SCENE);await wait_process_frames(4)
 assert_false(Fixture.take(d)!=null and Fixture.take(d).playing)
 assert_eq(d.runner.current().dit,"apprenti")
 assert_true(str(d.runner.current().texte).begins_with("(Abena presse"))
 var before:=d.host.state.party.to_dict();d._next();await wait_process_frames(16);var after:=d.host.state.party.to_dict()
 assert_eq(int(after.cauris)-int(before.cauris),80)
 assert_eq(int(after.sac.get("remede",0))-int(before.sac.get("remede",0)),2)
 await _end(d)
func test_saved_new_tableau_restores_one_herb_without_replaying_or_awarding():
 var d:=await Fixture.create(self);d.play(Fixture.SCENE);Fixture.take(d).settle();await wait_process_frames(3)
 var state:=GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(d.host.state.to_dict(),8)).payload)
 var party:=state.party.to_dict();await _end(d)
 var restored:=await Fixture.create(self);restored.host.state.flags=state.flags;restored.play(Fixture.SCENE)
 await wait_process_frames(6)
 var take:=Fixture.take(restored);assert_not_null(take)
 if take!=null:
  assert_false(take.playing);assert_eq(take.objects.size(),1)
  assert_true(is_instance_valid(take.objects.herbe_apprenti.node))
 assert_eq(restored.host.state.party.to_dict(),party)
 assert_true(bool(restored.host.state.flags.get("objet.herbe_cendre",false)),"aucune consommation au simple chargement du tableau")
 await _end(restored)

func test_real_hand_surfaces_stay_clear_during_approach_press_and_withdrawal():
 var d:=await Fixture.create(self);d.play(Fixture.SCENE)
 var take:=Fixture.take(d);assert_not_null(take)
 if take==null:await _end(d);return
 take.set_process(false)
 var own=SurfaceProbe.new();own.model=take.actors.abena.model;own.side="Right";own.model.skeleton.add_child(own)
 var other=SurfaceProbe.new();other.model=take.actors.apprenti.model;other.side="Left";other.model.skeleton.add_child(other)
 var times:Array[float]=[2.2,2.3,2.4,2.5,2.6,2.7,2.8,2.9,3.]
 for frame in range(18,65):times.append(float(frame)/8.)
 times.sort()
 for at:float in times:
  take._apply(at);await wait_process_frames(3);own.requested=true;other.requested=true;await wait_process_frames(3)
  var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(own,other)
  print("APPRENTI_CONTACT ",at," ",crossings.crossings)
  if int(crossings.crossings)>0:
   for example:Dictionary in crossings.examples:
    var groups:Array=[]
    for i in own.points.size():
     if str(own.points[i]) in [str(example.a),str(example.b)] and not groups.has(own.groups[i]):groups.append(own.groups[i])
    print("APPRENTI_CROSS ",at," ",groups," ",example)
  assert_eq(int(crossings.crossings),0,"pas de traversée réelle des mains à "+str(at))
 take.settle();await _end(d)

func _leaf_triangles(item:Node3D)->Array:
 var triangles:Array=[]
 for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):
  mesh.force_update_transform()
  for surface in mesh.mesh.get_surface_count():
   var arrays:=mesh.mesh.surface_get_arrays(surface)
   var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
   var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
   for i in range(0,indices.size()-2,3):triangles.append([mesh.global_transform*vertices[indices[i]],mesh.global_transform*vertices[indices[i+1]],mesh.global_transform*vertices[indices[i+2]]])
 return triangles
