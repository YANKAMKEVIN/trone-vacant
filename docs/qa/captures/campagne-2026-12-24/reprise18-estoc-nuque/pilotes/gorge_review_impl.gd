extends RefCounted
func run(tree: SceneTree) -> void:
 Engine.set_meta("qa",true)
 Graphics.setup("haut")
 var out := "/private/tmp/codex-gorge-v1"
 for arg: String in OS.get_cmdline_user_args():
  if arg.begins_with("--sortie="): out = arg.get_slice("=",1)
 var state := Boot.debug_state("chapitre3_region")
 state.flags["ch3.etape"] = "gorge"
 state.place = "source_region"
 state.position = Vector3(-98,0,93)
 state.position.y = RoomLayout.load_place(state.place).ground_y(-98,93)
 state.flags["_chapters_done"] = MusicCues.finished_ids(state.flags)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 place.shots_enabled = true
 tree.root.add_child(place)
 var no_text := Array(OS.get_cmdline_user_args()).has("--masquer-texte")
 if no_text:
  place.story.panel.text_label.self_modulate.a = 0.
  place.story.panel.speaker_label.self_modulate.a = 0.
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 for i in 12: await tree.process_frame
 if place.story.runner != null: place.story._end(false)
 DirAccess.make_dir_recursive_absolute(out)
 var recorder := load("res://build/forge/recorder.gd").new() as Node
 recorder.folder = out
 recorder.limit = 2000
 tree.root.add_child(recorder)
 var ended := [false]
 place.story.scene_finished.connect(func(id: String):
  if id == "ch3_04_soin": ended[0] = true)
 ScenePerformance.play(place.story,"gorge_dernier_chien",true)
 place.story.runner=null
 var scene := StoryCatalog.shared().scene("ch3_04_soin")
 for i in scene.steps.size():
  if scene.steps[i].get("pose",{}).has("deblocage.voie.soin"):
   state.flags[StoryRunner.RESUME_FLAG] = StoryCheckpoint.capture(scene,i,true)
   break
 place.story.play("ch3_04_soin")
 place.story.set_process(true)
 var tail := 0
 var since := 0
 var line := ""
 var marks: Array = []
 var contacts: Array = []
 var choice_tail := 0
 while not ended[0]:
  await recorder.frame_rendered
  if ended[0] or not is_instance_valid(place): break
  if recorder.frames == 180:
   for node: Node in place.get_children():
    if node is ScenePerformance and node.id == "gorge_soin_contact":
     print("NATIVE_PATIENT ",JSON.stringify(node.actors.ndeye.pose.last_points))
  if place.story.runner != null and place.story.runner.current_kind() == "choix":
   choice_tail += 1
   if choice_tail >= 48: break
  if place.story.panel.visible and place.story.runner != null and place.story.runner.current_kind() == "dit":
   var text := str(place.story.runner.current().get("texte",""))
   if text != line:
    line = text
    since = recorder.frames
    marks.append({"image":recorder.frames,"texte":text})
   if place.story.panel.is_waiting() and recorder.frames-since > 90:
    place.story.panel.tap()
 FileAccess.open(out.path_join("scene.json"),FileAccess.WRITE).store_string(JSON.stringify({"source":JSON.parse_string(FileAccess.get_file_as_string("res://build/source-mbanda-final.json")).commit,"prototype":false,"arret":"choix, scène construite","interpretation_sha256":FileAccess.get_sha256("res://data/recit/interpretation_3d.json"),"appuis_sha256":FileAccess.get_sha256("res://data/personnages/appuis_surface.json"), "texte_masque":no_text,"construite":true,"images":recorder.frames,"finie":ended[0],"reperes":marks},"  "))
 FileAccess.open(out.path_join("contacts.json"),FileAccess.WRITE).store_string(JSON.stringify(contacts,"  "))
 print("GORGE_CAPTURE_COMPLETE ",recorder.frames," ",ended[0])
 recorder.set_process(false)
 _stop_audio(tree.root)
 place.story._end(false)
 place.queue_free();recorder.queue_free()
 for i in 240:await tree.physics_frame
 _stop_audio(tree.root)
 for i in 25:
  OS.delay_msec(20)
  await tree.process_frame
  _stop_audio(tree.root)
 tree.quit()

func _stop_audio(node: Node):
 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
  node.stop()
  node.stream=null
 for child in node.get_children():_stop_audio(child)
