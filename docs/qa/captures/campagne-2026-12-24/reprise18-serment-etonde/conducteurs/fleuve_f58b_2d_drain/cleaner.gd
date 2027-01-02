extends Node
var closing:=false
func finish(boot:Node):
 if closing:return
 closing=true
 if SaveSystem.new("/private/tmp/codex-fleuve-f58b-2d-drain/final-save.json").write(Saves.state.to_dict())!=OK:push_error("QA_2D_FINAL_SAVE_FAILED");get_tree().quit(1);return
 var sampler:=get_tree().root.get_node_or_null("QASampler")
 if sampler!=null:sampler.set_process(false)
 SoundCaptions.clock=Callable()
 _stop_audio(get_tree().root)
 boot.queue_free()
 for i in 2:await get_tree().process_frame
 _stop_audio(get_tree().root)
 for i in 240:await get_tree().physics_frame
 _stop_audio(get_tree().root)
 for i in 4:await get_tree().process_frame
 get_tree().quit(0)
func _stop_audio(node:Node):
 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
  node.stop();node.stream=null
 for child in node.get_children():_stop_audio(child)
