class_name PerfLog2D
extends Node
## Mesure de la fluidité du jeu 2D pendant que le bot joue (`--bot=<parcours> --mesure-perf=<s>`,
## `tools/mesure_2d.sh`) : une ligne « PERF2D {…} » par lieu, promenade et combat séparés, avec le
## temps d'image (moyenne, 95e centile, pire), les images gelées et le temps de carte graphique.

## Une image plus longue se voit comme un accroc (ms).
const FREEZE_MS: float = 50.0

var boot: Boot2D
var duration: float = 60.0
var _elapsed: float = 0.0
var _segments: Dictionary = {}
var _order: Array[String] = []
var _last_us: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var ms := (now - _last_us) / 1000.0
	var first := _last_us == 0
	_last_us = now
	if first:
		return
	_elapsed += ms / 1000.0
	add_frame(segment(), ms, RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
	if ms > FREEZE_MS:
		print("GEL %.0f ms à %.1f s : %s" % [ms, _elapsed, _context()])
	if _elapsed >= duration:
		finish()


## Partie du jeu montrée : « lieu », « lieu/combat » ou « voyage ».
func segment() -> String:
	if boot == null or boot.place == null or not is_instance_valid(boot.place):
		return "hors_jeu"
	if boot.traveling:
		return "voyage"
	return boot.place.layout.id + ("/combat" if boot.place.get_node_or_null("FondCombat") != null else "")


## Ce qui vient d'apparaître quand une image gèle (pour trouver la cause).
func _context() -> String:
	var field := boot.place.get_node_or_null("Rencontres") as EncounterField2D if segment().ends_with("/combat") else null
	if field == null or field.battle_scene == null:
		return segment()
	var names: Array = []
	for node: Node in [field.battle_scene.stage, field.battle_scene]:
		for child in node.get_children().slice(-4):
			names.append(str(child.name))
	return "%s, %s" % [segment(), ", ".join(names)]


func add_frame(id: String, ms: float, gpu_ms: float) -> void:
	if not _segments.has(id):
		_segments[id] = {"images": PackedFloat32Array(), "gpu": PackedFloat32Array()}
		_order.append(id)
	for pair: Array in [["images", ms], ["gpu", gpu_ms]]:
		var samples: PackedFloat32Array = _segments[id][pair[0]]
		samples.append(pair[1])
		_segments[id][pair[0]] = samples


func report() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in _order:
		var frames: PackedFloat32Array = _segments[id].images
		var spent := PerfProbe.summarize(_segments[id])
		var worst := 0.0
		var freezes := 0
		for ms in frames:
			worst = maxf(worst, ms)
			freezes += 1 if ms > FREEZE_MS else 0
		out.append({"partie": id, "images": frames.size(), "ms_moy": spent.images.moy,
			"ms_p95": spent.images.p95, "ms_pire": snappedf(worst, 0.1), "gels": freezes,
			"gpu_moy": spent.gpu.moy, "gpu_p95": spent.gpu.p95})
	return out


## Le bot a fini son parcours avant la durée demandée : la mesure sort quand même.
func _exit_tree() -> void:
	finish()


func finish() -> void:
	if _order.is_empty() or not is_processing():
		return
	set_process(false)
	print("PERF2D " + JSON.stringify({"modele": OS.get_model_name(), "niveau": Graphics.tier,
		"memoire_video_mo": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1)}))
	for line in report():
		print("PERF2D " + JSON.stringify(line))
	print("PERF2D FIN")
