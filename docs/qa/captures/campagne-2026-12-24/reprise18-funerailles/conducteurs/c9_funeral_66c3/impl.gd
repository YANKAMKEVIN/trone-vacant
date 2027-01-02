extends RefCounted
func run(tree:SceneTree):
 var session:RefCounted=load("res://build/session_clean.gd").new()
 var recorder:Node=load("res://build/c9_funeral_66c3/recorder.gd").new();recorder.session=session;tree.root.add_child(recorder)
 await session.run(tree)
