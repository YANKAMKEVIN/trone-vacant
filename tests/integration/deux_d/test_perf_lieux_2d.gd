extends GutTest
## Performance de chaque lieu 2D au niveau « moyen » (data/perf/budget.json, section `deux_d`) :
## nœuds, mémoire vidéo estimée des textures et temps de construction de chacun des lieux, puis
## enchaînement de nombreux changements de lieu pour voir une fuite. Sans écran : on juge ce qui est
## mesurable à l'identique partout (comptes), pas le temps d'image (mesuré sur téléphone,
## tools/mesure_2d.sh). Le détail de chaque lieu est écrit dans build/perf_2d.json.

const REPORT: String = "res://build/perf_2d.json"
const REPORT_LEAK: String = "res://build/perf_2d_fuite.json"

var _budget: Dictionary = {}
var _previous_tier: String = ""


func before_all() -> void:
	_budget = (DataFile.load_dict(PerfBudget.PATH) as Dictionary).get("deux_d", {})
	_previous_tier = Graphics.tier
	Graphics.apply(str(_budget.get("tier", "moyen")))


func after_all() -> void:
	if not _previous_tier.is_empty():
		Graphics.apply(_previous_tier)


func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _ids() -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(MapLayout2D.ROOT):
		if file.ends_with(".json"):
			out.append(file.get_basename())
	out.sort()
	return out


func _place(id: String, moment: String) -> Place2D:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	var place := Place2D.create(state)
	add_child(place)
	place.story.set_physics_process(false)
	return place


func _count(node: Node) -> int:
	var total := 1
	for child in node.get_children():
		total += _count(child)
	return total


## Mémoire vidéo estimée (Mo) des textures distinctes d'un lieu : largeur × hauteur × 4 octets.
func texture_mb(place: Place2D) -> float:
	var seen: Dictionary = {}
	var bytes := 0
	for layer in place.layout.layers:
		var texture := load(str(layer.image)) as Texture2D
		if texture != null and not seen.has(texture.get_rid()):
			seen[texture.get_rid()] = true
			bytes += texture.get_width() * texture.get_height() * 4
	var stack: Array[Node] = [place]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())
		if not ("texture" in node):
			continue
		var texture := node.get("texture") as Texture2D
		if texture != null and not seen.has(texture.get_rid()):
			seen[texture.get_rid()] = true
			bytes += texture.get_width() * texture.get_height() * 4
	return bytes / 1048576.0


func test_every_place_stays_within_the_medium_budget() -> void:
	var rows: Array[Dictionary] = []
	for id in _ids():
		for moment in ["jour", "nuit"]:
			var started := Time.get_ticks_msec()
			var place := _place(id, moment)
			await wait_physics_frames(2)
			var build_ms := Time.get_ticks_msec() - started
			rows.append({"lieu": id, "moment": moment, "noeuds": _count(place),
				"texture_mo": snappedf(texture_mb(place), 0.1), "chargement_ms": build_ms})
			place.queue_free()
			await wait_process_frames(2)
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.texture_mo) > float(b.texture_mo))
	_write(rows)
	assert_gt(rows.size(), 0, "au moins un lieu mesuré")
	for row in rows:
		var label := "%s (%s)" % [row.lieu, row.moment]
		assert_lte(int(row.noeuds), int(_budget.noeuds_max), "%s : nœuds" % label)
		assert_lte(float(row.texture_mo), float(_budget.texture_mo_max), "%s : mémoire des textures (Mo)" % label)
		assert_lte(int(row.chargement_ms), int(_budget.chargement_ms_max), "%s : construction (ms)" % label)
	var top: Array = rows.slice(0, 5)
	gut.p("Lieux les plus lourds en textures : %s" % JSON.stringify(top))


func test_many_place_changes_do_not_leak() -> void:
	var ids := _ids()
	var changes := int(_budget.changements_de_lieu)
	# Un tour de chauffe : caches, shaders et ressources partagées se remplissent une fois.
	for i in 6:
		await _visit(ids[i % ids.size()])
	var nodes_before := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var objects_before := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var orphans_before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	for i in changes:
		await _visit(ids[(i * 7 + 3) % ids.size()])
	var nodes_after := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var objects_after := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var orphans_after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	gut.p("Après %d changements de lieu : nœuds %d → %d, objets %d → %d, orphelins %d → %d" % [
		changes, nodes_before, nodes_after, objects_before, objects_after, orphans_before, orphans_after])
	_write_leak({"changements": changes, "noeuds": nodes_after - nodes_before,
		"objets": objects_after - objects_before, "orphelins": orphans_after - orphans_before})
	assert_lte(nodes_after - nodes_before, int(_budget.fuite_noeuds_max), "nœuds laissés par les lieux quittés")
	assert_lte(objects_after - objects_before, int(_budget.fuite_objets_max), "objets laissés par les lieux quittés")
	assert_lte(orphans_after - orphans_before, int(_budget.fuite_noeuds_max), "nœuds orphelins")


func _visit(id: String) -> void:
	var place := _place(id, "jour")
	await wait_physics_frames(2)
	place.queue_free()
	await wait_process_frames(2)


func _write(rows: Array[Dictionary]) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var file := FileAccess.open(REPORT, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({"niveau": Graphics.tier, "lieux": rows}, "\t"))


func _write_leak(data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var file := FileAccess.open(REPORT_LEAK, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data, "\t"))
