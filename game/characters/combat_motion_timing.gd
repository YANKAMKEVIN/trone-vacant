class_name CombatMotionTiming
extends RefCounted
## Le contact reste fixe ; la préparation respire, l'accélération et le suivi sont distincts.


static func source_time(t: float, impact: float, end: float, style: Dictionary) -> float:
	if style.is_empty():
		return t
	var load_end := impact * float(style.get("charge_fin", 0.72))
	var source_load := impact * float(style.get("charge_source", 0.48))
	if t < load_end:
		return source_load * smoothstep(0.0, load_end, t)
	if t <= impact:
		var k := clampf((t - load_end) / maxf(impact - load_end, 0.001), 0.0, 1.0)
		return lerpf(source_load, impact, pow(k, float(style.get("acceleration", 0.72))))
	var follow := float(style.get("suivi", 0.12))
	var source_follow := minf(end, impact + follow * 1.5)
	if t < impact + follow:
		return lerpf(impact, source_follow, smoothstep(impact, impact + follow, t))
	return lerpf(source_follow, end, smoothstep(impact + follow, end, t))


static func accents(t: float, prep: float, impact: float, end: float,
		style: Dictionary) -> Vector3:
	if t <= prep:
		return Vector3(smoothstep(0.0, prep, t), 0, 0)
	if t <= impact:
		var k := smoothstep(prep, impact, t)
		return Vector3(1.0 - k, k, 0)
	var peak := minf(end, impact + float(style.get("suivi", 0.12)))
	if t <= peak:
		var k := smoothstep(impact, peak, t)
		return Vector3(0, 1.0 - k, k)
	return Vector3(0, 0, 1.0 - smoothstep(peak, end, t))
