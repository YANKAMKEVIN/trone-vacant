class_name PerfProbe
extends Node
## Mesure sur téléphone (`--mesure-perf=<secondes>`) : temps d'image moyen et 95e centile,
## appels de dessin, triangles, mémoire vidéo, comparés au budget du niveau en cours.
## Résultat dans `user://perf.json` et dans le journal (ligne « PERF … », lue par
## `tools/profile_device.sh` via adb logcat).

const RESULT_PATH: String = "user://perf.json"
## Secondes ignorées au départ (chargement, compilation des shaders).
const WARMUP: float = 2.0

var duration: float = 20.0
var _elapsed: float = 0.0
var _samples: PackedFloat32Array = PackedFloat32Array()
var _draw_calls: int = 0
var _primitives: int = 0


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < WARMUP:
		return
	_samples.append(delta * 1000.0)
	_draw_calls = maxi(_draw_calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	_primitives = maxi(_primitives, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	if _elapsed >= WARMUP + duration:
		_finish()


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
	result["frame_ms_avg"] = snappedf(total / maxf(1.0, _samples.size()), 0.01)
	result["video_mem_mb"] = snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1)
	result["overruns"] = PerfBudget.load_default().overruns(Graphics.tier, measure)
	var file := FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(result, "\t"))
	print("PERF " + JSON.stringify(result))
	set_process(false)
