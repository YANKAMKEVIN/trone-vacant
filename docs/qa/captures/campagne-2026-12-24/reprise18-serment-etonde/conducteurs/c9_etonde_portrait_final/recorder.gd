extends Node
var session:RefCounted
var folder:="/private/tmp/codex-fleuve-etonde-portrait-final-continu"
var tick:=0
var renders:=0
var frames:=0
var stopped:=false
var tail:=0
var recording:=false
var segments:Array=[]
var trace:Array=[]
func _ready():
 add_to_group("qa_recorder");process_priority=10000;RenderingServer.render_loop_enabled=false
 DirAccess.make_dir_recursive_absolute(folder)
func _process(delta:float):
 tick+=1
 if tick%6==0:_draw.call_deferred(delta*6.)
func _draw(delta:float):
 if stopped or not is_inside_tree():return
 var camera:=get_viewport().get_camera_3d()
 if camera!=null:camera.force_update_transform()
 RenderingServer.force_draw(false,delta);renders+=1
 var candidate=session.get("driver")
 if not is_instance_valid(candidate):return
 var driver:BotDriver=candidate
 var scene_id:=""
 var step_index:=-1
 if is_instance_valid(driver.place) and driver.place.story!=null:
  var runner:=driver.place.story.runner
  if runner!=null:scene_id=runner.scene.id;step_index=runner.index
 var selected:=scene_id in ["ch9_08_embuscade","ch9_09_aveu","ch9_12_funerailles","ch9_12_ekwalla","ch9_12_serment"]
 if scene_id=="ch9_08_embuscade" and step_index<8:selected=false
 if selected:
  if scene_id=="ch9_12_serment":
   var snapshot:=driver.place.state.to_dict().duplicate(true)
   var at:=driver.place.player.global_position
   snapshot["position"]=[at.x,at.y,at.z];snapshot["yaw"]=driver.place.player.facing
   if not FileAccess.file_exists(folder.path_join("serment-entree-save.json")):
    if SaveSystem.new(folder.path_join("serment-entree-save.json")).write(snapshot)!=OK:push_error("QA_OATH_SNAPSHOT_FAILED")
   trace.append({"frame":frames,"step":step_index,"hero":[at.x,at.y,at.z],"yaw":driver.place.player.facing,"voile_course":driver.place.player.model.has_node("SouffleAlma"),"camera":str(camera.get_path()) if camera!=null else "","camera_position":str(camera.global_position) if camera!=null else ""})
  if not recording or str(segments.back().scene)!=scene_id:
   segments.append({"scene":scene_id,"premiere_image":frames,"premiere_image_moteur":Engine.get_process_frames()})
   recording=true
   if scene_id=="ch9_08_embuscade" and not FileAccess.file_exists(folder.path_join("rive-apres-combat-save.json")):
    var snapshot:Dictionary=driver.place.state.to_dict().duplicate(true)
    var at:Vector3=driver.place.player.global_position
    snapshot["position"]=[at.x,at.y,at.z];snapshot["yaw"]=driver.place.player.facing
    if SaveSystem.new(folder.path_join("rive-apres-combat-save.json")).write(snapshot)!=OK:push_error("QA_AMBUSH_SNAPSHOT_FAILED")
  tail=24
 elif tail>0:tail-=6
 else:recording=false;return
 var error:=get_viewport().get_texture().get_image().save_jpg(folder.path_join("frame_%06d.jpg"%frames),.85)
 if error!=OK or frames>=16000:push_error("QA_CAPTURE_C9_FAILED");get_tree().quit(1);return
 segments.back()["derniere_image"]=frames;segments.back()["derniere_image_moteur"]=Engine.get_process_frames()
 frames+=1
func _exit_tree():
 FileAccess.open(folder.path_join("serment-trace.json"),FileAccess.WRITE).store_string(JSON.stringify(trace,"  "))
 var commit:String=JSON.parse_string(FileAccess.get_file_as_string("res://build/source-mbanda-final.json")).commit
 FileAccess.open(folder.path_join("capture.json"),FileAccess.WRITE).store_string(JSON.stringify({"source":commit,"images":frames,"rendus_parcours":renders,"segments":segments,"fps_film":4,"fps_simulation":24,"audio":false,"fenetre_minimisee_des_creation":true,"reste_parcours_rendu_non_enregistre":true},"  "))
 RenderingServer.render_loop_enabled=true
