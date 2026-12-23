class_name PerfProbe
extends Node
## Mesure sur téléphone (`--mesure-perf=<secondes>`) : temps d'image moyen et 95e centile,
## appels de dessin, triangles, mémoire vidéo, comparés au budget du niveau en cours. Pour savoir
## qui limite (mesure du S21, 11 décembre) : temps des scripts (`process`), de la physique, et
## temps de rendu du processeur et de la carte graphique (moyenne et 95e centile).
## Résultat dans `user://perf.json` et dans le journal (ligne « PERF … », lue par
## `tools/profile_device.sh` via adb logcat).

const RESULT_PATH: String = "user://perf.json"
## Secondes ignorées au départ (chargement, compilation des shaders).
const WARMUP: float = 2.0
## Une image plus longue que cela est « lente » : un à-coup que le joueur voit.
const SLOW_FRAME_MS: float = 50.0
## Durée d'une tranche (s) : une ligne « PERF_TRANCHE » dit où l'on est et ce qui limite à cet instant.
const SLICE: float = 2.0

var duration: float = 20.0
## Secondes ignorées au départ. 0 pour un combat : le coût de la cuisson des gestes, au début de
## l'affrontement, est justement ce qu'on veut voir (`frame_ms_max`, `frames_lentes`).
var warmup: float = WARMUP
var _elapsed: float = 0.0
var _samples: PackedFloat32Array = PackedFloat32Array()
var _draw_calls: int = 0
var _primitives: int = 0
var _slice_clock: float = 0.0
var _slice_from: int = 0
var _slice_calls: int = 0
var _slice_triangles: int = 0
## Temps par image (ms) : scripts, physique, rendu côté processeur, rendu côté carte graphique.
var _parts: Dictionary = {"process": PackedFloat32Array(), "physique": PackedFloat32Array(),
	"rendu_cpu": PackedFloat32Array(), "rendu_gpu": PackedFloat32Array()}


## Horodatage (µs) du début de la physique et des scripts de l'image en cours.
var _physics_start: int = 0
var _process_start: int = 0
## Horloge murale (µs) de l'image précédente : le `delta` du moteur est plafonné à 133 ms et cachait les gels.
var _last_tick: int = 0
var _process_ms: float = 0.0
var _physics_ms: float = 0.0


func _ready() -> void:
	# Les moniteurs TIME_PROCESS / TIME_PHYSICS_PROCESS restent à 0 hors débogueur : on chronomètre
	# soi-même, entre les signaux de l'arbre et le début du dessin.
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	get_tree().physics_frame.connect(func() -> void: _physics_start = Time.get_ticks_usec())
	get_tree().process_frame.connect(_on_process_frame)
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)


func _on_process_frame() -> void:
	var now := Time.get_ticks_usec()
	_physics_ms = (now - _physics_start) / 1000.0 if _physics_start > _process_start else 0.0
	_process_start = now


func _on_pre_draw() -> void:
	_process_ms = (Time.get_ticks_usec() - _process_start) / 1000.0


func _process(delta: float) -> void:
	_elapsed += delta
	var now := Time.get_ticks_usec()
	var real_ms := (now - _last_tick) / 1000.0 if _last_tick > 0 else delta * 1000.0
	_last_tick = now
	if _elapsed < warmup:
		return
	_samples.append(real_ms)
	_draw_calls = maxi(_draw_calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	_primitives = maxi(_primitives, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	# Valeurs de l'image précédente (complète) : scripts jusqu'au dessin, physique avant eux.
	var viewport := get_viewport().get_viewport_rid()
	_add("process", _process_ms)
	_add("physique", _physics_ms)
	_add("rendu_cpu", RenderingServer.viewport_get_measured_render_time_cpu(viewport)
		+ RenderingServer.get_frame_setup_time_cpu())
	_add("rendu_gpu", RenderingServer.viewport_get_measured_render_time_gpu(viewport))
	_slice_calls = maxi(_slice_calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	_slice_triangles = maxi(_slice_triangles, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	_slice_clock += delta
	if _slice_clock >= SLICE:
		print("PERF_TRANCHE " + JSON.stringify(slice()))
	if _elapsed >= warmup + duration:
		_finish()


## Bilan des images depuis la tranche précédente, avec le lieu, la place du héros et la scène en cours.
func slice() -> Dictionary:
	var parts := {}
	for key: String in _parts:
		parts[key] = (_parts[key] as PackedFloat32Array).slice(_slice_from)
	var frames := _samples.slice(_slice_from)
	var out := {"t": snappedf(_elapsed, 0.1), "images": frames.size(), "p95": snappedf(PerfBudget.p95(frames), 0.1),
		"max": snappedf(_samples_max(frames), 0.1), "appels": _slice_calls, "triangles": _slice_triangles,
		"temps_ms": PerfProbe.summarize(parts)}
	var place := get_parent().get("place") as Place if get_parent() is Boot else null
	if place != null and place.player != null and place.is_inside_tree():
		var at := place.player.global_position
		out["ou"] = "%s %s [%d, %d]" % [place.layout.id, place.climate.get("moment", ""), int(at.x), int(at.z)]
		out["scene"] = place.story.is_playing()
	_slice_clock = 0.0
	_slice_from = _samples.size()
	_slice_calls = 0
	_slice_triangles = 0
	return out


func _finish() -> void:
	var total := 0.0
	for sample in _samples:
		total += sample
	var measure := {
		"frame_ms_p95": snappedf(PerfBudget.p95(_samples), 0.01),
		"draw_calls": _draw_calls,
		"triangles": _primitives,
	}
	var result := measure.duplicate()
	result["model"] = OS.get_model_name()
	result["tier"] = Graphics.tier
	if not Graphics.overrides.is_empty():
		result["reglages"] = Graphics.overrides
	result["frames"] = _samples.size()
	result["frame_ms_max"] = snappedf(_samples_max(_samples), 0.01)
	result["frames_lentes"] = slow_frames(_samples)
	result["frame_ms_avg"] = snappedf(total / maxf(1.0, _samples.size()), 0.01)
	result["video_mem_mb"] = snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1)
	result["temps_ms"] = PerfProbe.summarize(_parts)
	result["overruns"] = PerfBudget.load_default().overruns(Graphics.tier, measure)
	var file := FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(result, "\t"))
	print("PERF " + JSON.stringify(result))
	set_process(false)


static func _samples_max(samples: PackedFloat32Array) -> float:
	var worst := 0.0
	for sample in samples:
		worst = maxf(worst, sample)
	return worst


## Nombre d'images plus longues que [constant SLOW_FRAME_MS].
static func slow_frames(samples: PackedFloat32Array) -> int:
	var count := 0
	for sample in samples:
		if sample > SLOW_FRAME_MS:
			count += 1
	return count


## Les tableaux compacts se copient : on remet le tableau complété dans le dictionnaire.
func _add(key: String, value: float) -> void:
	var samples: PackedFloat32Array = _parts[key]
	samples.append(value)
	_parts[key] = samples


## Moyenne et 95e centile de chaque part du temps d'image (ms, au centième).
static func summarize(parts: Dictionary) -> Dictionary:
	var result := {}
	for key in parts:
		var samples: PackedFloat32Array = parts[key]
		var total := 0.0
		for sample in samples:
			total += sample
		result[key] = {"moy": snappedf(total / maxf(1.0, samples.size()), 0.01),
			"p95": snappedf(PerfBudget.p95(samples), 0.01)}
	return result
