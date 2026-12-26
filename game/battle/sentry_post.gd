class_name SentryPost
## Les gardes d'un groupe postés par le récit (« postes » d'un placement) : en faction la lance au
## sol, chacun sa main et son souffle, puis leur course jusqu'à leurs places de combat, pour que le
## combat s'ouvre sur des soldats qu'on a vus venir (`approche` d'une réplique).

const TWEEN_META: StringName = &"approche"


## Met [param figure] en faction : arme [param weapon] dans la main extérieure (le second garde en
## miroir du premier), repos décalé pour que deux gardes ne respirent pas ensemble.
static func stand(figure: Node3D, weapon: String, index: int) -> void:
	SentrySpear.give(figure, weapon, "RightHand" if index % 2 == 0 else "LeftHand")
	var model := _model(figure)
	if model != null and model.player != null:
		model.player.advance(float(index) * model.player.current_animation_length * 0.5)
	var course: Dictionary = ArmamentMesh.data().get("course", {})
	figure.set_meta("phase_course", fposmod(float(index) * float(course.get("decalage_foulee", 0.5)), 1.0))


## Fait courir [param figure] jusqu'à [param to] (repère du parent) à [param speed] m/s, puis
## l'arrête tournée de [param yaw].
static func run(figure: Node3D, to: Vector3, yaw: float, speed: float) -> void:
	if figure.has_meta(TWEEN_META):
		return
	var model := _model(figure)
	var way := to - figure.position
	var spear := figure.get_node_or_null("Lance") as SentrySpear
	if model != null:
		model.play("run")
		# Deux gardes ne courent pas du même pied.
		if model.player != null and model.player.is_playing():
			model.player.seek(float(figure.get_meta("phase_course", 0.0))
				* model.player.current_animation_length)
	if spear != null:
		spear.carried = true
	figure.rotation.y = atan2(-way.x, -way.z)
	var tween := figure.create_tween()
	tween.tween_property(figure, "position", to, way.length() / maxf(speed, 0.1))
	tween.tween_callback(func() -> void:
		figure.rotation.y = yaw
		if spear != null:
			spear.carried = false
		if model != null:
			model.play("idle"))
	figure.set_meta(TWEEN_META, tween)


static func running(figure: Node3D) -> bool:
	var tween: Tween = figure.get_meta(TWEEN_META) if figure.has_meta(TWEEN_META) else null
	return tween != null and tween.is_running()


static func _model(figure: Node3D) -> CharacterModel:
	for child in figure.get_children():
		if child is CharacterModel:
			return child
	return null
