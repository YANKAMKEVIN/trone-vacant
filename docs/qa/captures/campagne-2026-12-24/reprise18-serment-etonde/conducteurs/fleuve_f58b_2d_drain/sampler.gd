extends Node
var tick:=0
var draws:=0
func _ready():
 process_priority=10000;RenderingServer.render_loop_enabled=false
 DirAccess.make_dir_recursive_absolute("/private/tmp/codex-fleuve-f58b-2d-drain")
func _process(delta:float):
 tick+=1
 if tick%30==0:_draw.call_deferred(delta*30)
func _draw(delta:float):
 if not is_inside_tree():return
 RenderingServer.force_draw(false,delta);draws+=1
 if draws%100==1:
  get_viewport().get_texture().get_image().save_jpg("/private/tmp/codex-fleuve-f58b-2d-drain/frame_%06d.jpg"%tick,.85)
func _exit_tree():
 FileAccess.open("/private/tmp/codex-fleuve-f58b-2d-drain/record.json",FileAccess.WRITE).store_string(JSON.stringify({"simulation":60,"rendus":draws,"moteur_frames":tick,"audio":false,"controle_natif_minimise":true},"  "))
 RenderingServer.render_loop_enabled=true
