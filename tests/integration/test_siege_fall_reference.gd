extends GutTest
## Mesures du vrai corps, indépendantes du dialogue ; elles ne remplacent pas la revue native.
var places: Array[Place]=[]
var names: Dictionary
var reduced: bool
func before_each():
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
func after_each():
 for place in places:
  if is_instance_valid(place):place.queue_free()
 await wait_process_frames(6)
 places.clear()
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced
func _place(phase: String, dear: String="abena") -> Place:
 var state:=Boot.debug_state("chapitre14_region")
 state.place="capitale_region"
 state.flags["ch14.etape"]=phase
 state.flags["serment.grand_fleuve"]="jure"
 state.flags["fin.etre_cher"]=dear
 state.flags["fin.issue"]="prix_fort"
 state.position=Vector3(92,0,-12.4) if phase=="porte" else Vector3(0,0,-66)
 ChapterCards.mark_seen(state.flags)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 places.append(place)
 place.shots_enabled=false
 await wait_physics_frames(6)
 place.story.set_physics_process(false)
 var id:="ch14_04_porte" if phase=="porte" else "ch14_05_jonction"
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene(id),state.flags)
 place.story.cast.refresh()
 return place
func _take(place: Place, key: String) -> ScenePerformance:
 ScenePerformance.play(place.story,key,true)
 await wait_physics_frames(6)
 for node in place.get_children():
  if node is ScenePerformance and node.id==key:return node
 return null
func test_etondes_skull_and_forearms_stay_above_the_ground() -> void:
 var place:=await _place("porte")
 var take:=await _take(place,"porte_tombe")
 assert_not_null(take)
 if take==null or not take.actors.has("etonde"):return
 var actor: Dictionary=take.actors.etonde
 var ground:=place.layout.ground_y(actor.body.position.x,actor.body.position.z)
 for frame in 12:
  await wait_physics_frames(1)
  assert_gte(float(actor.pose.last_points.Head.y)-ground,.11,"crâne hors du sol")
  for side in ["Left","Right"]:
   assert_gte(float(actor.pose.last_points[side+"ForeArm"].y)-ground,.04,"avant-bras hors du sol")
func test_the_junctions_fallen_bodies_are_supported_without_new_rewards() -> void:
 for dear in ["abena","nafi","boue"]:
  var place:=await _place("jonction",dear)
  var party:=place.state.party.to_dict()
  var take:=await _take(place,"jonction_fleches")
  assert_true(take.actors.has(dear),dear)
  if not take.actors.has(dear):continue
  var actor: Dictionary=take.actors[dear]
  var ground:=place.layout.ground_y(actor.body.position.x,actor.body.position.z)
  assert_gte(float(actor.pose.last_points.Head.y)-ground,.11,dear+" : crâne hors du sol")
  assert_true(place.state.party.to_dict()==party,"aucun gain pour poser le corps")
func test_etondes_camera_keeps_her_standing_head_before_the_fall() -> void:
 var place:=await _place("porte")
 var take:=await _take(place,"porte_tombe")
 if take==null or not take.actors.has("etonde"):return
 var model: CharacterModel=take.actors.etonde.model
 var idle:=str(model.entry.clips.idle)
 model.player.play(idle,0.0)
 model.player.seek(0.0,true)
 model.player.advance(0.0)
 model.player.pause()
 take._apply(0.0)
 await wait_physics_frames(6)
 var plan: Dictionary=take.spec.plans[0]
 var camera:=Camera3D.new()
 place.add_child(camera)
 camera.position=take._world(plan.de)
 camera.fov=float(plan.champ)
 camera.look_at(place.to_global(take._world(plan.regard)))
 assert_true(camera.is_position_in_frustum(take.actors.etonde.pose.last_face),"le plan ne doit pas commencer sur un visage coupé")
func test_the_twins_hold_the_fallen_bodys_real_hands() -> void:
 var place:=await _place("jonction","abena")
 var take:=await _take(place,"jonction_fleches")
 if take==null or not take.actors.has("abena"):return
 for frame in 8:
  await wait_physics_frames(1)
  var hero_body:=StagingCast.find(place,place.story.cast,"kame")
  var hand:=PerformanceReach.palm(hero_body.skeleton,"RightHand")
  var sister:=PerformanceReach.palm(take.actors.sika.model.skeleton,"RightHand")
  var right:=PerformanceReach.palm(take.actors.abena.model.skeleton,"RightHand")
  var left:=PerformanceReach.palm(take.actors.abena.model.skeleton,"LeftHand")
  assert_lt((hand.get("center",Vector3.INF) as Vector3).distance_to(right.get("center",Vector3.INF)),.025,"Kamé tient la vraie paume")
  assert_lt((sister.get("center",Vector3.INF) as Vector3).distance_to(left.get("center",Vector3.INF)),.025,"Sika tient la vraie paume")
func test_the_hands_are_lowered_before_the_twins_rise_without_teleporting() -> void:
 var place:=await _place("jonction","abena")
 var held:=await _take(place,"jonction_fleches")
 var origin:=place.player.position
 var sister_origin: Vector3=held.actors.sika.body.position
 ScenePerformance.play(place.story,"jonction_debout")
 var recovery: ScenePerformance
 for node in place.get_children():
  if node is ScenePerformance and node.id=="jonction_debout":recovery=node
 assert_not_null(recovery)
 if recovery==null:return
 recovery.set_process(false)
 recovery._apply(0.0)
 await wait_physics_frames(6)
 assert_lt(place.player.position.distance_to(origin),.02,"départ réel du héros")
 assert_lt((recovery.actors.sika.body.position as Vector3).distance_to(sister_origin),.02,"départ réel de Sika")
 var raised: Vector3=recovery.actors.abena.pose.last_points.RightHand
 recovery._apply(.85)
 await wait_physics_frames(6)
 var lowered: Vector3=recovery.actors.abena.pose.last_points.RightHand
 assert_lt(lowered.y,raised.y-.1,"la main est reposée avant le relevé")
 assert_almost_eq(float(recovery.hero.pose.contact_weight),0.,.001)
 for t in [1.2,2.7,3.1,4.8]:
  recovery._apply(t)
  await wait_physics_frames(6)
 for at in [3.1,3.4,3.7,4.0,4.3,4.6,4.8]:
  recovery._apply(at)
  await wait_physics_frames(6)
  for foot: String in ["LeftFoot","RightFoot"]:
   var p: Vector3=recovery.hero.pose.last_points[foot]
   for bone: String in ["Head","Spine2"]:
    var body: Vector3=recovery.actors.abena.pose.last_points[bone]
    assert_gt(Vector2(p.x,p.z).distance_to(Vector2(body.x,body.z)),.35,"les appuis contournent le crâne et le torse")
 assert_gt(float(recovery.hero.pose.last_points.Spine2.y)-15.,1.,"Kamé finit debout")
 assert_gt(float(recovery.actors.sika.pose.last_points.Spine2.y)-15.,1.,"Sika finit debout")
 assert_gte(float(recovery.actors.abena.pose.last_points.Head.y)-15.,.11,"corps soutenu")
 recovery.settle()
 place.story._end(false)
 await wait_physics_frames(6)
 assert_true(place.player.is_physics_processing(),"contrôle rendu")

func test_skip_and_reduced_motion_leave_the_same_recovery_without_gains() -> void:
 for quiet in [false,true]:
  var place:=await _place("jonction","abena")
  var party:=place.state.party.to_dict()
  await _take(place,"jonction_fleches")
  place.shots_enabled=true
  Settings.values.switches["mouvements_reduits"]=quiet
  ScenePerformance.play(place.story,"jonction_debout")
  var take: ScenePerformance
  for node in place.get_children():
   if node is ScenePerformance and node.id=="jonction_debout":take=node
  assert_not_null(take)
  if take==null:continue
  if not quiet:
   assert_true(take.playing)
   take.settle()
  await wait_physics_frames(8)
  assert_false(take.playing)
  assert_almost_eq(place.player.position.z,-67.,.01)
  assert_almost_eq(float(take.hero.pose.contact_weight),0.,.001)
  assert_eq(place.state.party.to_dict(),party)
  place.story._end(false)
  await wait_physics_frames(6)
  assert_true(place.player.is_physics_processing(),"après libération différée du tableau")

func test_a_saved_held_hand_restores_without_replaying_the_fall_or_rewards() -> void:
 var place:=await _place("jonction","abena")
 await _take(place,"jonction_fleches")
 var reopened:=SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8))
 assert_true(reopened.ok)
 if not reopened.ok:return
 var saved:=GameState.from_dict(reopened.payload)
 var party:=saved.party.to_dict()
 place.queue_free()
 await wait_physics_frames(6)
 var restored:=Place.create(saved)
 places.append(restored)
 add_child_autofree(restored)
 restored.shots_enabled=false
 await wait_physics_frames(6)
 restored.story.set_physics_process(false)
 restored.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch14_05_jonction"),saved.flags)
 ScenePerformance.restore(restored.story,"ch14_05_jonction")
 await wait_physics_frames(8)
 var take: ScenePerformance
 for node in restored.get_children():
  if node is ScenePerformance and node.id=="jonction_fleches":take=node
 assert_not_null(take)
 if take==null:return
 assert_false(take.playing)
 assert_lt(float(take.hero.pose.last_contact_error.Right),.025)
 assert_eq(saved.party.to_dict(),party)

func test_an_active_tidiane_uses_one_adult_story_body_during_the_fall() -> void:
 var place:=await _place("jonction","tidiane_guerrier")
 var take:=await _take(place,"jonction_fleches")
 assert_not_null(take)
 if take==null:return
 assert_true(take.actors.has("tidiane"))
 if not take.actors.has("tidiane"):return
 assert_same(take.actors.tidiane.body,place.story.cast.member("cher_tidiane"))
 assert_true(str(take.actors.tidiane.model.entry.model).contains("tidiane_adulte"))
 if place.followers!=null:
  for follower: Dictionary in place.followers.followers:
   if follower.id=="tidiane_guerrier":assert_false(follower.body.is_visible_in_tree(),"aucun double suiveur debout")
