extends RefCounted
## Une bête du bestiaire jouée dans une prise, avec son modèle et ses clips existants.
## Elle appartient à la prise : aucun combattant ni figurant n'est déplacé ou doublé.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	var entry: Dictionary = take.objects.get(key, {})
	var beast: CharacterModel = entry.get("node")
	if not is_instance_valid(beast):
		beast = CharacterModel.create(str(spec.modele))
		if beast == null: return
		beast.name = "Bete_" + key
		take.add_child(beast)
		entry = {"node": beast, "anim": ""}
		take.objects[key] = entry
	var frames: Array = spec.images
	var from: Dictionary = frames[0]
	var to: Dictionary = frames.back()
	for i in range(1, frames.size()):
		if at <= float(frames[i].temps):
			from = frames[i - 1]
			to = frames[i]
			break
	var k := clampf((at - float(from.temps)) / maxf(float(to.temps) - float(from.temps), .001), 0.0, 1.0)
	var point := Vector2(from.position[0], from.position[1]).lerp(Vector2(to.position[0], to.position[1]), k)
	# Un bond reste une parabole courte entre deux appuis au sol.
	var hop := float(from.get("bond", 0.0)) * 4.0 * k * (1.0 - k)
	# `hauteur` : corps tenu en l'air (m), le temps qu'une gueule reste accrochée à un bras.
	hop += lerpf(float(from.get("hauteur", 0.0)), float(to.get("hauteur", 0.0)), k)
	beast.position = Vector3(point.x, take.place.layout.ground_y(point.x, point.y) + hop, point.y)
	beast.rotation.y = lerp_angle(deg_to_rad(float(from.yaw)), deg_to_rad(float(to.yaw)), smoothstep(0.0, 1.0, k))
	# `cabre` : l'avant-train se lève (degrés), pour qu'une gueule atteigne un bras tendu.
	beast.rotation.x = deg_to_rad(lerpf(float(from.get("cabre", 0.0)), float(to.get("cabre", 0.0)), k))
	beast.visible = at < float(spec.get("disparait", INF))
	var usage := str(from.get("anim", "idle"))
	if usage != str(entry.anim):
		entry.anim = usage
		if bool(from.get("une_fois", false)): beast.play_once(usage)
		else: beast.play(usage)
	if beast.player == null: return
	beast.player.speed_scale = float(from.get("vitesse_anim", 1.0))
	# `fige` : l'image tenue du clip (s), par exemple la gueule refermée d'une morsure.
	if from.has("fige"):
		beast.player.speed_scale = 0.0
		beast.player.seek(float(from.fige), true)
