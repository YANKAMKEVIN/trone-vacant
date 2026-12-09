class_name PerfBudget
extends RefCounted
## Budget de performance par niveau (`data/perf/budget.json`) et comparaison d'une mesure.
## Une mesure est un dictionnaire aux mêmes clés que le budget (frame_ms_p95, draw_calls,
## triangles, shadow_lights) ; une clé absente de la mesure n'est pas jugée.

const PATH: String = "res://data/perf/budget.json"
const LIMIT_KEYS: Array[String] = ["frame_ms_p95", "draw_calls", "triangles", "shadow_lights"]

var tiers: Dictionary = {}
var package: Dictionary = {}
var reference_tier: String = "moyen"


static func load_default() -> PerfBudget:
	return PerfBudget.from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> PerfBudget:
	var budget := PerfBudget.new()
	budget.tiers = data.get("tiers", {})
	budget.package = data.get("package", {})
	budget.reference_tier = (data.get("reference", {}) as Dictionary).get("tier", "moyen")
	return budget


func limits(tier: String) -> Dictionary:
	return tiers.get(tier, {})


## Dépassements de [param measure] au niveau [param tier] : une ligne lisible par clé
## dépassée (vide si le budget est tenu, ou si le niveau est inconnu : ligne d'erreur).
func overruns(tier: String, measure: Dictionary) -> Array[String]:
	var result: Array[String] = []
	if not tiers.has(tier):
		result.append("niveau %s absent du budget" % tier)
		return result
	var limit := limits(tier)
	for key in LIMIT_KEYS:
		if measure.has(key) and limit.has(key) and float(measure[key]) > float(limit[key]):
			result.append("%s : %s > %s (niveau %s)" % [key, measure[key], limit[key], tier])
	return result


## 95e centile d'une liste de durées (ms) ; 0 si elle est vide.
static func p95(samples: PackedFloat32Array) -> float:
	if samples.is_empty():
		return 0.0
	var sorted := samples.duplicate()
	sorted.sort()
	var index := clampi(ceili(0.95 * sorted.size()) - 1, 0, sorted.size() - 1)
	return sorted[index]
