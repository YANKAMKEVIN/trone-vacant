extends Node
## Le rendu est forcé après les mises à jour, même si la fenêtre QA est minimisée.
signal frame_rendered
var folder:String
var fps:int=24
var frames:int=0
var first_frame:int=-1
var limit:int=1200
func _ready() -> void:
 process_mode=Node.PROCESS_MODE_ALWAYS
 process_priority=10000
 RenderingServer.render_loop_enabled=false
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
func _process(delta:float) -> void:
 _draw.call_deferred(delta)
func _draw(delta:float) -> void:
 if not is_inside_tree():return
 var lens:=get_viewport().get_camera_3d()
 if lens!=null:lens.force_update_transform()
 RenderingServer.force_draw(false,delta)
 var picture:=get_viewport().get_texture().get_image()
 var path:=folder.path_join("frame_%06d.jpg"%frames)
 if picture.save_jpg(path,.85)!=OK:
  push_error("SEQ_ECRITURE_IMPOSSIBLE "+path)
  get_tree().quit(1)
  return
 if first_frame<0:first_frame=Engine.get_process_frames()
 frames+=1
 frame_rendered.emit()
 if frames>=limit:
  push_error("SEQ_LIMITE_ATTEINTE")
  get_tree().quit(1)
func _exit_tree() -> void:
 FileAccess.open(folder.path_join("recorder.json"),FileAccess.WRITE).store_string(JSON.stringify({"images":frames,"premiere_image_moteur":first_frame,"derniere_image_moteur":Engine.get_process_frames()},"  "))
 RenderingServer.render_loop_enabled=true
