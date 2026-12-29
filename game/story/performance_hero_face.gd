extends RefCounted
## Les humeurs écrites sur le héros doivent jouer aussi sur son vrai visage.
## Une prise sans humeur explicite conserve la direction faciale déjà en place.

static func update(take: ScenePerformance, sample: Dictionary) -> void:
	var mood := str(sample.get("humeur", ""))
	if mood.is_empty(): return
	var face := FaceLife.of(take.hero.get("model"))
	if face == null: return
	take.hero["face_override"] = true
	preload("res://game/story/performance_expression.gd").apply(face,sample)
	face.look(take.hero.pose.focus_point)


static func release(take: ScenePerformance) -> void:
	if not bool(take.hero.get("face_override", false)): return
	var face := FaceLife.of(take.hero.get("model"))
	if face != null:
		face.feel("")
		face.look(Vector3.INF)
