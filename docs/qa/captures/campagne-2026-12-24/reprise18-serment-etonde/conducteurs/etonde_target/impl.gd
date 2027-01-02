extends RefCounted
func run(tree:SceneTree):
 Engine.set_meta("qa",true);Graphics.setup("haut")
 var loaded:=SaveEnvelope.unwrap(FileAccess.get_file_as_string("/private/tmp/codex-fleuve-a36-continu/rive-apres-combat-save.json"))
 if not loaded.ok:push_error("QA_INVALID_ENVELOPE");return 1
 var state:=GameState.from_dict(loaded.payload);state.flags.erase(StoryRunner.RESUME_FLAG);state.flags["ch9.etape"]="serment";state.flags["recit.ch9_11_tour"]=true;state.flags["fleuve.vannes"]="reprises";state.flags["recit.ch9_08_embuscade"]=true;state.moment="matin";state.position=Vector3(-5,0,2);state.yaw=0.;state.flags["recit.ch9_12_funerailles"]=true;state.flags["serment.grand_fleuve"]="refuse" if "refus" in str(OS.get_cmdline_user_args()) else "jure";ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 if "arrivee" in str(OS.get_cmdline_user_args()):state.position=Vector3(-2.3,0,.1);state.yaw=2.16
 if "alignee" in str(OS.get_cmdline_user_args()):state.position=Vector3(-4,0,2.05);state.yaw=2.16
 if "entree-reelle" in str(OS.get_cmdline_user_args()):
  var entry:=SaveEnvelope.unwrap(FileAccess.get_file_as_string("/private/tmp/codex-fleuve-etonde-final-continu/serment-entree-save.json"))
  if not entry.ok:push_error("QA_INVALID_OATH_ENTRY");return 1
  state=GameState.from_dict(entry.payload);state.flags.erase(StoryRunner.RESUME_FLAG);state.flags.erase(ScenePerformance.TABLEAU_FLAG);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;tree.root.add_child(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 for i in 12:await tree.process_frame
 var tag:="base"
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--qa-nom="):tag=arg.get_slice("=",1)
 var out:="/private/tmp/etonde-target-"+tag;DirAccess.make_dir_recursive_absolute(out)
 var recorder=load("res://build/funeral_target/recorder.gd").new();recorder.folder=out;recorder.limit=4000;tree.root.add_child(recorder)
 var ledger=load("res://build/aveu_target/ledger.gd").new();ledger.recorder=recorder;ledger.place=place;tree.root.add_child(ledger);place.story.line_presented.connect(ledger.line)
 var before:=state.party.to_dict();var scene:=StoryCatalog.shared().scene("ch9_12_serment")
 var first:=0
 for i in scene.steps.size():
  if scene.steps[i].get("id","")==("fleuve_serment_refus" if "refus" in tag else "fleuve_serment_etonde"):first=i;break
 state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,first,false)
 place.player.model.rush(true) # Arrivée en course, pour vérifier la disparition réelle du voile.
 place.story.play(scene.id);place.story.set_process(true)
 var complete:=false
 var wind_frames:=0
 var wrong_camera:=0
 var frames_info:Array=[]
 while recorder.frames<3900:
  await recorder.frame_rendered
  if place.player.model.has_node("SouffleAlma"):wind_frames+=1
  var active:=place.get_viewport().get_camera_3d()
  for child:Node in place.get_children():
   if child is ScenePerformance and child.id.begins_with("fleuve_serment_") and child.playing and active!=child.camera:wrong_camera+=1
  if recorder.frames in [1,48,60,74,96,120,144,180,240]:frames_info.append({"frame":recorder.frames,"camera":str(active.get_path()) if active!=null else "","camera_position":str(active.global_position) if active!=null else "","heros_position":str(place.player.global_position),"orientation":place.player.facing})
  var runner:=place.story.runner
  if runner==null:complete=true;break
  if runner.current_kind()=="dit" and not place.story._waiting_event and not ledger.events.is_empty() and recorder.frames-int(ledger.events.back().frame)>144:
   complete=true;break
  elif runner.current_kind()=="choix":complete=true;break
 recorder.set_process(false)
 var result:={"source":JSON.parse_string(FileAccess.get_file_as_string("res://build/source-mbanda-final.json")).commit,"origine":"checkpoint post-combat C9 a36 ; phase serment, résultat du serment, matin, position et orientation vers Étondè reconstruits explicitement pour cette capture ciblée","phase_reconstruite":true,"parcours_continu":false,"images":recorder.frames,"dialogues":ledger.events,"party_inchangee":before==state.party.to_dict(),"capture_terminee":complete,"scene_terminee":false,"arret_apres_premiere_replique":true,"audio":false,"arrivee_course_injectee":true,"images_avec_voile_course":wind_frames,"images_camera_interpretee_non_courante":wrong_camera,"cadres":frames_info}
 if "entree-reelle" in tag:result.origine="premier état observé du vrai serment C9 f58b ; reprise de capture au geste, sans nouvelle arrivée imposée";result["origine_checkpoint"]="/private/tmp/codex-fleuve-etonde-final-continu/serment-entree-save.json"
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
