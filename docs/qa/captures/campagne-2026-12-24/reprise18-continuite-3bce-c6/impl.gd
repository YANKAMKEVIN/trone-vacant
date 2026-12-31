extends RefCounted
func run(tree: SceneTree):
 var session: RefCounted=load("res://build/session_clean.gd").new()
 var recorder: Node=load("res://build/reprise18_c6_3bce/recorder.gd").new()
 recorder.session=session
 tree.root.add_child(recorder)
 await session.run(tree)
