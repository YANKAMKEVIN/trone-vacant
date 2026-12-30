extends RefCounted
func run(tree:SceneTree):
 Engine.set_meta("qa",true);Graphics.setup("haut")
 var state:=Boot.debug_state("chapitre6_region")
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var out:="/private/tmp/paddle-reference-v11-1170";DirAccess.make_dir_recursive_absolute(out)
 var recorder=load("res://build/forge/recorder.gd").new();recorder.folder=out;recorder.limit=2400;tree.root.add_child(recorder)
 var place:=Place.create(state);place.shots_enabled=true;tree.root.add_child(place)
 var line:="";var since:=0;var marks:Array=[]
 while recorder.frames<2350:
  await recorder.frame_rendered
  if place.story.runner==null:
   if bool(state.flags.get("province.lacs_de_brume",false)):break
   continue
  if place.story.runner.current_kind()!="dit":continue
  var text:=str(place.story.runner.current().get("texte",""))
  if text!=line:line=text;since=recorder.frames;marks.append({"image":since,"texte":text})
  if recorder.frames-since>=120:place.story._next()
 for i in 24:await recorder.frame_rendered
 recorder.set_process(false)
 var good:=bool(state.flags.get("province.lacs_de_brume",false)) and place.story.runner==null
 FileAccess.open(out.path_join("scene.json"),FileAccess.WRITE).store_string(JSON.stringify({"images":recorder.frames,"reperes":marks,"province":state.flags.get("province.lacs_de_brume",false),"controle_rendu":place.player.forced_input==Vector2.INF,"audio":false,"construite":true},"  "))
 if place.story.runner!=null:place.story._end(false)
 place.queue_free();recorder.queue_free()
 for i in 24:await tree.process_frame
 tree.quit(0 if good else 1)
