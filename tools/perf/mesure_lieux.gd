extends SceneTree
## Triangles de chaque lieu de la campagne, personnages du récit compris, au moment le plus chargé ([StoryMoments]).
## Usage : godot --headless --path . -s tools/perf/mesure_lieux.gd [-- niveau=bas sortie=build/perf/triangles.json toutes lieu…]
## Une ligne par lieu, celle de son arrivée la plus lourde ; « toutes » : une ligne par arrivée. Le tableau Markdown : python3 tools/perf/tableau_lieux.py. Rien n'est jugé ici : une mesure, pas un test.
##
## Compté : géométrie complète des maillages visibles (jamais les niveaux de détail que Godot choisit au loin), avec les
## fichiers que le niveau charge vraiment. Dans une région continue, l'œil se pose sur chaque personnage du moment ; le décor
## suit ses distances d'affichage, un personnage compte à moins de [constant SEEN] m.

const SEEN: float = 60.0
const GROUPS := {"Joueur": "heros", "Compagnons": "compagnons", "Personnages": "recit", "Vie": "figurants",
	"Faune": "faune", "Rencontres": "ennemis"}

var _cache: Dictionary = {}
var _by_place: Dictionary = {}
var _scenes: Dictionary = {}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "bas"
	var target := "res://build/perf/triangles.json"
	var only: Array[String] = []
	var every := false
	for word in OS.get_cmdline_user_args():
		if word.begins_with("niveau="):
			tier = word.trim_prefix("niveau=")
		elif word.begins_with("sortie="):
			target = word.trim_prefix("sortie=")
		elif word == "toutes":
			every = true
		else:
			only.append(word)
	root.get_node("Graphics").apply(tier)
	_find_arrivals()
	var rows: Array = []
	var places: Array = _by_place.keys()
	places.sort()
	for id: String in places:
		if not only.is_empty() and not only.has(id):
			continue
		var worst := {}
		for arrival: Dictionary in _by_place[id].values():
			var row: Dictionary = await _measure(id, arrival, tier)
			if every and not row.is_empty():
				rows.append(row)
				print("%s : %d (ch. %d %s, %s)" % [id, row.total, row.chapitre, row.eclairage, row.moment])
			if not row.is_empty() and int(row.total) > int(worst.get("total", -1)):
				worst = row
		if worst.is_empty():
			print("NON MESURÉ ", id)
			continue
		if every:
			continue
		rows.append(worst)
		print("%s : %d (%s)" % [id, worst.total, worst.moment])
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.total) > int(b.total))
	DirAccess.make_dir_recursive_absolute(target.get_base_dir())
	FileAccess.open(target, FileAccess.WRITE).store_string(JSON.stringify({"niveau": tier, "lieux": rows}, " ", false))
	quit()


## Arrivées de la campagne : {lieu: {clé: {chapitre, eclairage}}}, lues dans les scènes, les déclencheurs et les parcours du bot.
func _find_arrivals() -> void:
	for id in StoryCatalog.scene_ids():
		var chapter := StoryMoments.chapter_of(id + ".")
		if chapter >= 0:
			_scenes[id] = DataFile.load_dict(StoryCatalog.scene_path(id)).get("etapes", [])
			_walk(_scenes[id], chapter)
	for file in DirAccess.get_files_at("res://data/bot"):
		var name_ := file.get_basename()
		var chapter := 0 if name_ == "prologue" else name_.trim_prefix("chapitre").to_int() if name_.begins_with("chapitre") else -1
		var route := DataFile.load_dict("res://data/bot/" + file)
		if chapter >= 0:
			for step: Dictionary in route.get("etapes", [route]):
				_arrive(str(step.get("place", "")), chapter, "")
			_arrive(str(DataFile.load_dict("res://data/debug_start/" + file).get("place", "")), chapter, "")
	for id: String in _by_place.keys():
		for condition in _conditions(id):
			for branch in StoryMoments.branches(condition):
				for key: String in branch:
					var chapter := StoryMoments.chapter_of(key)
					if chapter >= 0 and branch[key] != null:
						_arrive(id, chapter, "")
				if branch.get("eclairage") is String and str(branch.eclairage) in ["fete", "nuit"]:
					_arrive(id, 0, str(branch.eclairage))


func _walk(step: Variant, chapter: int) -> void:
	if step is Dictionary:
		if step.get("lieu") is String:
			_arrive(step.lieu, chapter, str(step.get("eclairage", "")))
		for value: Variant in step.values():
			_walk(value, chapter)
	elif step is Array:
		for value: Variant in step:
			_walk(value, chapter)


func _arrive(id: String, chapter: int, lighting: String) -> void:
	if id.is_empty() or id.begins_with("banc_"):
		return
	if not _by_place.has(id):
		_by_place[id] = {}
	_by_place[id]["%d/%s" % [chapter, lighting]] = {"chapitre": chapter, "eclairage": lighting}


func _conditions(id: String) -> Array[String]:
	var out: Array[String] = []
	for entry in StoryCatalog.actors(id) + StoryCatalog.triggers(id).filter(
			func(t: Dictionary) -> bool: return t.get("pnj", false) is String or t.get("pnj", false) == true):
		if not str(entry.get("si", "")) in out:
			out.append(str(entry.get("si", "")))
	return out


func _measure(id: String, arrival: Dictionary, tier: String) -> Dictionary:
	var chapter: int = arrival.chapitre
	var start := DataFile.load_dict("res://data/debug_start/%s.json" % ("prologue" if chapter == 0 else "chapitre%d" % chapter))
	start.place = id
	start.position = [0.0, 0.0, 0.0]
	(start.flags as Dictionary).erase("eclairage")
	if not str(arrival.eclairage).is_empty():
		start.flags["eclairage"] = arrival.eclairage
	var place := await _build(start, tier)
	if place == null:
		return {}
	var best := _worst_moment(place, chapter)
	place.free()
	# Le lieu est rebâti avec les drapeaux du pire moment, le héros à côté : figurants, ennemis et compagnons sont les vrais.
	start.flags = best.flags
	start.position = [best.eye.x, 0.0, best.eye.z] if best.region else [0.0, 0.0, 0.0]
	place = await _build(start, tier)
	var sums := _sum(_items(place), best.eye if best.region else null)
	var row := {"lieu": id, "chapitre": chapter, "eclairage": arrival.eclairage, "moment": best.depuis, "region": best.region}
	var total := 0
	for key: String in ["decor"] + GROUPS.values():
		row[key] = int(sums.get(key, 0))
		total += int(row[key])
	row.total = total
	row.presents = Array(place.story.cast.members.filter(func(m: Dictionary) -> bool: return (m.body as Node3D).visible)
		.map(func(m: Dictionary) -> String: return str(m.who)))
	row.detail = _heaviest(place, best.eye if best.region else null)
	place.free()
	return row


func _build(start: Dictionary, tier: String) -> Node:
	var state: GameState = GameState.from_dict(start.duplicate(true))
	HeroNames.flags = state.flags  # l'âge des jumeaux, comme l'autoload Saves en jeu
	var place: Node = load("res://game/world/place.gd").create(state)
	if place == null:
		return null
	root.add_child(place)
	root.get_node("Graphics").apply_to_scene(place)
	for i in 4:
		await physics_frame
	if place.life != null:
		place.life.choose(Vector2(place.player.global_position.x, place.player.global_position.z))
	assert(tier == root.get_node("Graphics").tier)
	return place


## Moment et point de vue les plus lourds : les personnages posés par le récit, plus le décor à portée.
func _worst_moment(place: Node, chapter: int) -> Dictionary:
	var region: bool = place.layout.region != null
	var members: Array = place.story.cast.members
	var weight := {}
	for m: Dictionary in members:
		weight[m.si] = int(weight.get(m.si, 0)) + _tree(m.body)
	var conditions: Array[String] = []
	conditions.assign(weight.keys())
	conditions.sort_custom(func(a: String, b: String) -> bool: return weight[a] > weight[b])
	# Héros et compagnons suivent l'œil partout : ils ne départagent pas les points de vue.
	var scenery := _items(place).filter(func(item: Dictionary) -> bool: return not item.group in ["recit", "heros", "compagnons"]) if region else []
	var spots := {}
	var best := {"flags": place.state.flags, "depuis": "", "eye": place.player.global_position, "region": region, "poids": -1}
	for moment in StoryMoments.of(conditions, place.state.flags, chapter, StoryMoments.steps_of(_scenes, chapter)):
		var here := members.filter(func(m: Dictionary) -> bool: return StoryScene.holds(str(m.si), moment.flags))
		var eyes: Array = here.map(func(m: Dictionary) -> Vector3: return (m.body as Node3D).global_position) if region else []
		eyes.append(place.player.global_position)
		for eye: Vector3 in eyes:
			if region and not spots.has(eye):
				var around := _sum(scenery, eye)
				spots[eye] = around.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
			var load_: int = spots.get(eye, 0)
			for m: Dictionary in here:
				if not region or (m.body as Node3D).global_position.distance_to(eye) < SEEN:
					load_ += _tree(m.body)
			if load_ > int(best.poids):
				best.merge({"flags": moment.flags, "depuis": moment.depuis, "eye": eye, "poids": load_}, true)
	return best


## Maillages visibles de [param place] : {group, at, near, far, triangles, name}.
func _items(place: Node) -> Array:
	var out: Array = []
	for node: GeometryInstance3D in place.find_children("*", "GeometryInstance3D", true, false):
		if not node.is_visible_in_tree():
			continue
		var count := _triangles(node)
		if count == 0:
			continue
		var group := "decor"
		var top: Node = node
		while top.get_parent() != place:
			top = top.get_parent()
		group = GROUPS.get(str(top.name), "decor")
		out.append({"group": group, "at": node.global_position, "near": node.visibility_range_begin,
			"far": node.visibility_range_end, "triangles": count, "node": node})
	return out


func _sum(items: Array, eye: Variant) -> Dictionary:
	var out := {}
	for item in items:
		if eye is Vector3:
			var away := (item.at as Vector3).distance_to(eye)
			if away < item.near or (item.far > 0.0 and away > item.far) or (item.group != "decor" and away > SEEN):
				continue
		out[item.group] = int(out.get(item.group, 0)) + int(item.triangles)
	return out


## Les postes les plus lourds : le décor par sous-nœud et par modèle, pour savoir où alléger.
func _heaviest(place: Node, eye: Variant) -> Array:
	var sums := {}
	for item in _items(place):
		if _sum([item], eye).is_empty():
			continue
		var path := str(place.get_path_to(item.node)).split("/")
		var key := "/".join(path.slice(0, 3))
		sums[key] = int(sums.get(key, 0)) + int(item.triangles)
	var keys: Array = sums.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return sums[a] > sums[b])
	return keys.slice(0, 40).map(func(k: String) -> Array: return [k, sums[k]])


func _tree(body: Node) -> int:
	var sum := 0
	for node in body.find_children("*", "GeometryInstance3D", true, false):
		sum += _triangles(node)
	return sum


func _triangles(node: Node) -> int:
	if node is MeshInstance3D:
		return _of_mesh((node as MeshInstance3D).mesh)
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var many := (node as MultiMeshInstance3D).multimesh
		return _of_mesh(many.mesh) * (many.visible_instance_count if many.visible_instance_count >= 0 else many.instance_count)
	if node is GPUParticles3D:
		return _of_mesh((node as GPUParticles3D).draw_pass_1) * (node as GPUParticles3D).amount
	if node is CPUParticles3D:
		return _of_mesh((node as CPUParticles3D).mesh) * (node as CPUParticles3D).amount
	return 0


func _of_mesh(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	if not _cache.has(mesh):
		var sum := 0
		for surface in mesh.get_surface_count():
			sum += SceneStats._surface_triangles(mesh, surface)
		_cache[mesh] = sum
	return _cache[mesh]
