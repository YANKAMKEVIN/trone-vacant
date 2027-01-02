extends RefCounted
func run(tree:SceneTree):
 Engine.set_meta("qa",true);Graphics.setup("haut")
 var loaded:=SaveEnvelope.unwrap(FileAccess.get_file_as_string("/private/tmp/codex-fleuve-a36-continu/rive-apres-combat-save.json"))
 if not loaded.ok:push_error("QA_INVALID_ENVELOPE");return 1
 var state:=GameState.from_dict(loaded.payload);state.flags.erase(StoryRunner.RESUME_FLAG);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;tree.root.add_child(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 for i in 12:await tree.process_frame
 var tag:="base"
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--qa-nom="):tag=arg.get_slice("=",1)
 var out:="/private/tmp/rive-target-"+tag;DirAccess.make_dir_recursive_absolute(out)
 var recorder=load("res://build/rive_target/recorder.gd").new();recorder.folder=out;recorder.limit=2400;tree.root.add_child(recorder)
 var ledger=load("res://build/rive_target/ledger.gd").new();ledger.recorder=recorder;tree.root.add_child(ledger);place.story.line_presented.connect(ledger.line)
 var before:=state.party.to_dict();var scene:=StoryCatalog.shared().scene("ch9_08_embuscade")
 state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,8,true)
 place.story.play(scene.id);place.story.set_process(true)
 var complete:=false
 while recorder.frames<2300:
  await recorder.frame_rendered
  var runner:=place.story.runner
  if runner==null:break
  if runner.current_kind()=="dit" and not place.story._waiting_event and not ledger.events.is_empty() and recorder.frames-int(ledger.events.back().frame)>72:
   if str(runner.current().get("dit",""))=="ekwalla":complete=true;break
   place.story._next()
 recorder.set_process(false)
 var result:={"source":JSON.parse_string(FileAccess.get_file_as_string("res://build/source-mbanda-final.json")).commit,"origine":"vrai checkpoint après combat du parcours C9 a36, reprise ciblée à son premier geste","phase_reconstruite":true,"parcours_continu":false,"images":recorder.frames,"dialogues":ledger.events,"party_inchangee":before==state.party.to_dict(),"rive_terminee":complete,"audio":false}
 FileAccess.open(out.path_join("result.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
 _stop_audio(tree.root);place.queue_free();ledger.queue_free();recorder.queue_free()
 for i in 240:await tree.physics_frame
 _stop_audio(tree.root)
 # Laisser finir les libérations du conducteur et les décodeurs hors scène.
 for i in 25:
  OS.delay_msec(20)
  await tree.process_frame
  _stop_audio(tree.root)
 return 0 if complete else 1
func _stop_audio(node:Node):
 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:node.stop();node.stream=null
 for child in node.get_children():_stop_audio(child)
