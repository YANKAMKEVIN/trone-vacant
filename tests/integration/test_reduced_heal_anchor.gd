extends GutTest
## La lueur se pose après les os, même si la mise en scène ne joue aucune image.
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
func after_each() -> void:
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced

func test_reduced_skipped_and_restored_heals_follow_the_performed_wound() -> void:
 for mode in ["reduit","passe","repris"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduit"
  var place:=await _place()
  ScenePerformance.play(place.story,"tamo_soin",mode=="repris")
  var take:=place.get_node("Interpretation") as ScenePerformance
  if mode=="passe":take.settle()
  await wait_physics_frames(6)
  var patient: PerformancePose=take.actors.tamo.pose
  var offset: Array=take.spec.objets.lueur_tamo[0].cible.decalage
  var wound: Vector3=patient.last_points.Spine2+Vector3(offset[0],offset[1],offset[2])
  var glow: Node3D=take.objects.lueur_tamo.node
  var gap:=glow.global_position.distance_to(wound)
  assert_lt(gap,.01,mode+": effet sur la plaie après déformation")
  var eye:=place.get_viewport().get_camera_3d()
  var toward: Vector3=(eye.global_position-glow.global_position).normalized()
  assert_gt((-glow.global_basis.z).dot(toward),.999,"la lueur fait face à la caméra depuis sa vraie position")
  print("HEAL_ANCHOR ",mode," ",gap)
  place.story._end(false)
  place.free()
  await wait_physics_frames(2)
  assert_false(is_instance_valid(glow),"l’ancrage quitte la scène avec le soin")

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
