class_name AudioSuspend
extends RefCounted
## Met en pause les lecteurs qui jouent sous un nœud, puis ne rend que ceux qu'elle a arrêtés
## (reprise au même endroit du son). Un lecteur déjà en pause (pause de l'arbre) n'est jamais
## touché. [member filter] (lecteur → vrai) restreint aux lecteurs voulus. Logique sans son réel.

var filter: Callable = Callable()
var _held: Array = []


## Met en pause les lecteurs de [param root] et de ses descendants ; rend leur nombre.
func suspend(root: Node) -> int:
	var count := 0
	for node in _players(root):
		if bool(node.get("playing")) and not bool(node.get("stream_paused")) \
				and (not filter.is_valid() or bool(filter.call(node))):
			node.set("stream_paused", true)
			_held.append(node)
			count += 1
	return count


## Remet en route ce qui a été mis en pause ; rend leur nombre.
func resume() -> int:
	var count := 0
	for node: Variant in _held:
		if is_instance_valid(node):
			(node as Node).set("stream_paused", false)
			count += 1
	_held.clear()
	return count


func held() -> int:
	return _held.size()


static func _players(root: Node) -> Array:
	var out: Array = []
	if root is AudioStreamPlayer or root is AudioStreamPlayer2D or root is AudioStreamPlayer3D:
		out.append(root)
	for child in root.get_children():
		out.append_array(_players(child))
	return out
