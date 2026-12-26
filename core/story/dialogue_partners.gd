class_name DialoguePartners
extends RefCounted
## À qui s'adresse chaque réplique d'une scène (logique pure) : le dernier qui a parlé à celui
## qui parle, sinon celui à qui il a parlé, sinon le héros, sinon le plus proche visible.

## Qui a parlé à qui : locuteur → interlocuteur, du plus ancien au plus récent.
var spoken: Dictionary


func _init(memory: Dictionary = {}) -> void:
	spoken = memory


func remember(speaker: String, partner: String) -> void:
	spoken.erase(speaker)  # réinsérée en dernier : l'ordre dit qui a parlé en dernier
	spoken[speaker] = partner


## [param has_body] : id → vrai s'il a un corps à l'image ; [param face] : id → Vector3.
func find(speaker: String, hero: String, visible: Array, has_body: Callable, face: Callable,
		reach: float) -> String:
	var addressed: Array = spoken.keys()
	addressed.reverse()
	for id: String in addressed:
		if spoken[id] == speaker and id != speaker and has_body.call(id):
			return id
	if spoken.has(speaker) and has_body.call(str(spoken[speaker])):
		return str(spoken[speaker])
	if speaker != hero and has_body.call(hero):
		return hero
	var from: Vector3 = face.call(speaker if has_body.call(speaker) else hero)
	var best := ""
	var best_d := reach
	for id: String in visible:
		if id == speaker or not has_body.call(id):
			continue
		var d: float = (face.call(id) as Vector3).distance_to(from)
		if d < best_d:
			best = id
			best_d = d
	return best
