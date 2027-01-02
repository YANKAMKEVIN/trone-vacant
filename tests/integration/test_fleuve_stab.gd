extends GutTest
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
func before_each():
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
func _place()->Place:
 var state:=Boot.debug_state("chapitre9_region")
 state.flags["ch9.etape"]="embuscade";state.moment="nuit"
 state.position=Vector3(-97.4,1.4,73.9);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_08_embuscade"),state.flags)
 place.story.cast.refresh()
 return place
func test_the_real_spear_tip_reaches_pa_eboas_torso_before_the_fall():
 var place:=await _place();ScenePerformance.play(place.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var weapon:Node3D=take.objects.lance_modou.node
 var mesh:=weapon.get_child(0) as MeshInstance3D
 var point:=Vector3(0,mesh.mesh.get_aabb().end.y,0)
 var receiver=load("res://tests/helpers/skin_contact_probe.gd").new();receiver.model=take.actors.pa_eboa.model;receiver.region="Spine";receiver.triangle_region="Spine"
 receiver.model.skeleton.add_child(receiver)
 var rows:Array=[];var best:=INF
 var original_scale:=weapon.global_basis.get_scale()
 var grip=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();grip.weapon=weapon
 take.actors.modou.model.skeleton.add_child(grip)
 for at:float in [1.8,2.,2.15,2.3,2.5]:
  take._apply(at);receiver.requested=true;grip.requested=true;await wait_process_frames(3)
  var tip:Vector3=(grip.report.mesh_transform as Transform3D)*point
  assert_eq(receiver.frame,int(grip.report.frame),"pointe et peau dans la même image")
  var near=load("res://tests/helpers/triangle_nearest.gd");var search=near.build(receiver.triangles)
  var result:Dictionary=near.nearest(tip,search,receiver.triangles)
  var gap:=sqrt(float(result.distance));best=minf(best,gap)
  assert_false(grip.report.is_empty(),"mesure dans la pile des modificateurs")
  for side:String in ["Left","Right"]:assert_almost_eq(float(grip.report.paumes[side]),.023,.003,"deux paumes sur la hampe rigide")
  assert_lte(float(grip.report.erreur_os),.0001,"longueurs anatomiques conservées")
  assert_true((grip.report.echelle as Vector3).is_equal_approx(original_scale),"la lance ne s’allonge pas")
  if is_equal_approx(at,1.8):assert_gt(gap,.3,"préparation avant le contact")
  if is_equal_approx(at,2.15):assert_lte(gap,.02,"contact au temps de l’impact avant la réaction")
  if is_equal_approx(at,2.5):assert_gt(gap,.3,"retrait avant la chute")
  rows.append({"temps":at,"pointe":str(tip),"torse":str(result.point),"distance":gap,"modou":str(take.actors.modou.body.global_position),"pa_eboa":str(take.actors.pa_eboa.body.global_position)})
 _report("TV_QA_FLEUVE_STAB",rows)
 assert_lte(best,.04,"la pointe atteint réellement le vêtement du torse, pas une cible théorique")
 take.settle();place.free();await wait_process_frames(4)

func test_saved_caption_restores_the_stab_tableau_without_replaying_or_rewards():
 var first:=await _place();ScenePerformance.play(first.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in first.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.settle();await wait_process_frames(3)
 var scene:=StoryCatalog.shared().scene("ch9_08_embuscade")
 first.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,13,true)
 var state:=GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(first.state.to_dict(),8)).payload)
 var party:=state.party.to_dict();first.free();await wait_process_frames(4)
 var second:=await _place();second.story.runner=null
 second.state.flags=state.flags.duplicate(true);HeroNames.flags=second.state.flags
 second.story.play(scene.id);await wait_process_frames(8)
 var restored:ScenePerformance
 for node:Node in second.get_children():
  if node is ScenePerformance and node.id=="rive_perche":restored=node
 assert_not_null(restored)
 if restored!=null:
  assert_false(restored.playing,"le coup n'est pas rejoué à la reprise de sa légende")
  assert_true(is_instance_valid(restored.objects.lance_modou.node))
  var holder:Node=restored.actors.modou.model.skeleton.get_node_or_null("Porte_lance_modou")
  assert_not_null(holder,"une seule attache pour la lance rendue")
  assert_eq(restored.objects.lance_modou.node.get_parent(),holder)
 assert_eq(second.state.party.to_dict(),party,"ni butin, ni équipement, ni expérience au chargement")
 second.story._end(false);second.free();await wait_process_frames(4)

func test_the_real_skin_does_not_snap_back_upright_at_the_fall_clip_start():
 var place:=await _place();ScenePerformance.play(place.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var probes:Array=[]
 for region:String in ["Spine","Head","RightHand","RightForeArm"]:
  var probe=load("res://tests/helpers/skin_contact_probe.gd").new();probe.model=take.actors.pa_eboa.model;probe.region=region
  probe.model.skeleton.add_child(probe);probes.append(probe)
 var before:Array=[];var rows:Array=[]
 # Le raccord suit la vraie préparation ; un saut depuis la création laisse la première pose du bind.
 for frame in 66:
  take._apply(frame/24.);await wait_process_frames(1)
 take._apply(2.74);await wait_process_frames(2)
 for probe:Node in probes:probe.requested=true
 for i in 4:
  await wait_process_frames(1)
  if probes.all(func(probe:Node):return not probe.requested):break
 for probe:Node in probes:assert_false(probe.requested)
 for probe:Node in probes:before.append(probe.points.duplicate())
 take._apply(2.76);await wait_process_frames(2)
 for probe:Node in probes:probe.requested=true
 for i in 4:
  await wait_process_frames(1)
  if probes.all(func(probe:Node):return not probe.requested):break
 for probe:Node in probes:assert_false(probe.requested)
 for index in probes.size():
  var probe:Node=probes[index];var maximum:=0.
  assert_eq(probe.points.size(),before[index].size())
  for i in probe.points.size():maximum=maxf(maximum,(probe.points[i] as Vector3).distance_to(before[index][i]))
  rows.append({"region":probe.region,"deplacement_20ms":maximum})
  assert_lte(maximum,.06,"pas de redressement brutal de la vraie peau au raccord du clip")
 _report("TV_QA_FLEUVE_STAB_SEAM",rows)
 take.settle();place.free();await wait_process_frames(4)

func _report(variable:String,rows:Array):
 var path:=OS.get_environment(variable)
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
