extends Node
var session: RefCounted
var folder:="/private/tmp/codex-reprise18-3bce-c6-films"
var phase:=""
var counts: Dictionary={}
var first: Dictionary={}
var last: Dictionary={}
var tick:=0
var total:=0
func _ready():
 process_priority=10000
 DirAccess.make_dir_recursive_absolute(folder)
 RenderingServer.render_loop_enabled=false
func _process(delta: float):
 tick+=1
 if tick%3==0:_draw.call_deferred(delta*3.)
func _draw(delta: float):
 if not is_inside_tree():return
 var current:=str(session.get("route_id"))
 if current.is_empty():current="chapitre6_region"
 if current!=phase:
  phase=current
  DirAccess.make_dir_recursive_absolute(folder.path_join(phase))
  if not counts.has(phase):counts[phase]=0;first[phase]=Engine.get_process_frames()
 var camera:=get_viewport().get_camera_3d()
 if camera!=null:camera.force_update_transform()
 RenderingServer.force_draw(false,delta)
 var error:=get_viewport().get_texture().get_image().save_jpg(folder.path_join(phase).path_join("frame_%06d.jpg"%int(counts[phase])),.85)
 if error!=OK or total>=90000:get_tree().quit(1)
 counts[phase]=int(counts[phase])+1;total+=1;last[phase]=Engine.get_process_frames()
func _exit_tree():
 FileAccess.open(folder.path_join("capture.json"),FileAccess.WRITE).store_string(JSON.stringify({"images":counts,"premieres_images_moteur":first,"dernieres_images_moteur":last,"fps_film":8,"fps_simulation":24,"source":"3bce94b5","audio":false},"  "))
 RenderingServer.render_loop_enabled=true
