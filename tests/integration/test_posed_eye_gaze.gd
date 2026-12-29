extends GutTest
const Probe := preload("res://tests/helpers/posed_eye_probe.gd")

func test_hd_eyes_keep_the_partner_when_the_head_turns_in_a_dialogue() -> void:
 await _check("alma_adulte",false)

func test_projected_eyes_use_the_same_performed_head_as_the_face_painting() -> void:
 await _check("alma",true)

func _check(id: String, projected: bool) -> void:
 var previous:=get_viewport().get_camera_3d()
 var body:=CharacterModel.create(id,{})
 add_child_autofree(body)
 var camera:=Camera3D.new()
 add_child_autofree(camera)
 camera.position=Vector3(0,1.5,-3)
 camera.look_at(Vector3(0,1.3,0))
 camera.make_current()
 var face:=FaceLife.of(body)
 assert_not_null(face)
 if face==null:
  body.free();camera.free()
  return
 assert_eq(face.projected,projected,"les deux techniques de visage sont couvertes")
 var pose:=DialoguePose.attach(body.skeleton,body)
 pose.set_posture({"tete":{"tourne":25,"penche":10}})
 face.look(Vector3(0,body.height()*.9,-2))
 var probe:=Probe.new()
 probe.face=face
 body.skeleton.add_child(probe)
 await wait_physics_frames(90)
 assert_gt(probe.samples,20,"mesure après le vrai correcteur de tête")
 assert_gt(probe.maximum_goal,.1,"les yeux ont une correction réelle à accomplir")
 assert_lt(probe.maximum_error,.06,"l’iris suit la tête rendue, pas sa pose avant retouche")
 print("POSED_EYE ",id," ",probe.samples," ",probe.maximum_error)
 body.free()
 camera.free()
 if is_instance_valid(previous):previous.make_current()
 await wait_process_frames(2)
