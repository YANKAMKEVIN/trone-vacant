extends GutHookScript
func run():
 var tree:=Engine.get_main_loop() as SceneTree
 var before:Array=[];_snapshot(tree.root,before)
 _stop(tree.root)
 for i in 12:await tree.physics_frame
 _stop(tree.root)
 for i in 4:await tree.process_frame
 var after:Array=[];_snapshot(tree.root,after)
 FileAccess.open("/private/tmp/ekok-night-audio-drain.json",FileAccess.WRITE).store_string(JSON.stringify({"avant":before,"apres":after,"attente_physics_frames":12,"profil_qa_seulement":true},"  "))
func _snapshot(node:Node,out:Array):
 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
  if node.stream!=null:out.append({"noeud":str(node.get_path()),"classe":node.stream.get_class(),"source":node.stream.resource_path,"joue":node.playing})
 for child in node.get_children():_snapshot(child,out)
func _stop(node:Node):
 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
  node.stop();node.stream=null
 for child in node.get_children():_stop(child)
