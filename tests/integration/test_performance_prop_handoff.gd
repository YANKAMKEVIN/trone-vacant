extends GutTest
const Prop=preload("res://game/story/performance_prop.gd")
var names:Dictionary
func before_each():names=HeroNames.flags
func after_each():HeroNames.flags=names
func _place() -> Place:
 var state:=Boot.debug_state("chapitre4_region")
 state.flags["ch4.etape"]="fievre_kossa";ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=false;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 return place
func _take(place:Place) -> ScenePerformance:
 var take:=ScenePerformance.new();take.place=place;take.spec={};place.add_child(take)
 return take
func _put(take:ScenePerformance,key:String="natte_fils_kossa"):
 Prop.update(take,key,[{"temps":0,"modele":"res://assets/decor/interieurs/natte_tissee.glb","point":[83.5,0,70.65],"rotation_deg":[0,0,0]}],0)
func test_transferred_mat_survives_the_previous_take_and_leaves_with_its_current_owner():
 var place:=await _place();var old:=_take(place);_put(old)
 var mat:Node3D=old.objects.natte_fils_kossa.node;var identity:=mat.get_instance_id()
 print("KOSSA_MAT_BOUNDS ",PropPlacer.bounds(mat))
 var current:=_take(place);_put(current)
 assert_false(old.objects.has("natte_fils_kossa"));assert_eq(current.objects.natte_fils_kossa.node.get_instance_id(),identity)
 old.queue_free();await wait_process_frames(4)
 assert_true(is_instance_valid(mat),"la fin du tableau précédent ne supprime pas la natte transférée")
 if is_instance_valid(mat):assert_eq(mat.get_parent(),current)
 current.queue_free();await wait_process_frames(4)
 assert_false(is_instance_valid(mat),"le dernier propriétaire libère bien l'accessoire")
func test_untransferred_mat_leaves_with_its_original_take():
 var place:=await _place();var take:=_take(place);_put(take)
 var mat:Node3D=take.objects.natte_fils_kossa.node
 take.queue_free();await wait_process_frames(4)
 assert_false(is_instance_valid(mat))
func test_distinct_patient_mats_keep_their_own_owner():
 var place:=await _place();var first:=_take(place);_put(first)
 var second:=_take(place);_put(second,"natte_rempart")
 var mat:Node3D=first.objects.natte_fils_kossa.node;var other:Node3D=second.objects.natte_rempart.node
 assert_ne(mat,other);first.queue_free();await wait_process_frames(4)
 assert_false(is_instance_valid(mat));assert_true(is_instance_valid(other))
func test_a_restore_that_leaves_then_returns_to_one_hand_keeps_the_same_object():
 var place:=await _place();var old:=_take(place)
 var phase:={"temps":0,"modele":"res://assets/personnages/variantes/acc_calebasse.glb","acteur":"sika","os":"RightHand","hauteur":.075}
 Prop.update(old,"tissu_aube",[phase],0)
 var cloth:Node3D=old.objects.tissu_aube.node;var identity:=cloth.get_instance_id()
 var restored:=_take(place);Prop.update(restored,"tissu_aube",[{"temps":0,"modele":phase.modele,"point":[4.2,.012,3.5],"hauteur":.075}],0)
 var current:=_take(place);Prop.update(current,"tissu_aube",[phase],0)
 await wait_process_frames(4)
 assert_true(is_instance_valid(cloth),"l'attache libérée de l'ancienne pose ne détruit pas la nouvelle")
 if not is_instance_valid(cloth):return
 assert_eq(cloth.get_instance_id(),identity)
 assert_true(cloth.get_parent() is BoneAttachment3D)
 assert_false(cloth.get_parent().is_queued_for_deletion())
 assert_eq(current.objects.tissu_aube.node,cloth)
