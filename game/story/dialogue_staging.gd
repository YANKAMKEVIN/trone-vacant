class_name DialogueStaging
extends Node
## Mise en scène des dialogues dans un lieu 3D (docs/tech/mise_en_scene.md) : une caméra par
## réplique choisie par [DialogueCut] et cadrée par [DialogueFrame] (plan large, champ-contrechamp
## par-dessus l'épaule, plan rapproché, gros plan), et le jeu des personnages ([DialoguePose] :
## posture de l'humeur, regard vers l'interlocuteur, hochement, animation « parler »).
##
## La caméra glisse depuis celle d'exploration à la première réplique et y revient à la fin ;
## un changement de locuteur coupe. Sans personne à filmer (voix hors champ), la caméra sur
## l'épaule de [FollowCamera] reprend. « Mouvements réduits » : coupes seulement, sans flottement.

## Hauteur du visage d'un volume neutre (sans modèle), en m.
const VOLUME_FACE: float = 1.48
## Lettres par seconde du panneau (durée du geste « parler »).
const LETTERS_PER_S: float = 45.0
## Distance de recherche d'un interlocuteur proche (m) [D].
const PARTNER_REACH: float = 8.0
## Distance gardée entre la caméra et un mur qui la masquerait (m).
## Part de son humeur gardée par celui qui écoute [D].
const LISTENING: float = 0.4

var director: StoryDirector
var place: Place
var settings: Dictionary = DialogueCut.shared()
var cut: DialogueCut
var camera: Camera3D
## Plan en cours (vide : la caméra d'exploration filme) : {"plan", "oeil", "vise", "fov", "qui"}.
var shot: Dictionary = {}
## Corps parlants de la scène : id → {frame, skeleton, model, pose, body}.
var bodies: Dictionary = {}
var reduced_motion: bool = false
var _from: Dictionary = {}
var _to: Dictionary = {}
var _glide: float = 0.0
var _glide_t: float = 0.0
var _leaving: bool = false
var _time: float = 0.0
var _last_other: Dictionary = {}
var _talk_until: Dictionary = {}
var _moods: Dictionary = {}
var _sight: DialogueSight = DialogueSight.new()
var _key: DialogueKeyLight


static func attach(target: StoryDirector) -> DialogueStaging:
	var staging := DialogueStaging.new()
	staging.name = "MiseEnScene"
	staging.director = target
	staging.place = target.place
	target.add_child(staging)
	target.scene_started.connect(staging._on_started)
	target.scene_finished.connect(staging._on_finished)
	target.line_presented.connect(staging._on_line)
	return staging


func _on_started(_scene_id: String) -> void:
	cut = DialogueCut.new(settings)
	bodies.clear()
	_last_other.clear()
	_talk_until.clear()
	_moods.clear()
	_leaving = false
	reduced_motion = Settings.values.switch("mouvements_reduits") if Settings.values != null else false


## Une réplique ou un choix est montré : plan, posture et regard.
func _on_line(step: Dictionary) -> void:
	if cut == null or place == null or place.player == null:
		return
	var choosing := StoryScene.kind_of(step) == "choix"
	var hero := place.player.hero
	var speaker := hero if choosing else str(step.get("dit", ""))
	var mood := DialogueCut.NEUTRAL if choosing else DialogueCut.mood_of(step, settings)
	var who := speaker if not _body(speaker).is_empty() else ""
	# Deux PNJ peuvent se parler sans s’adresser au héros témoin.
	var partner := str(step.get("interlocuteur", ""))
	if partner == speaker or _body(partner).is_empty():
		partner = _partner_for(speaker)
	if who.is_empty():
		# Voix hors champ : on filme celui qui écoute (le héros), sans geste.
		who = partner if not partner.is_empty() else (hero if not _body(hero).is_empty() else "")
		partner = ""
	if who.is_empty():
		_to_follow()
		return
	var move := cut.choice(who, not partner.is_empty()) if choosing else \
		cut.next_line(who, mood, not partner.is_empty(), str(step.get("plan", "")))
	_act(who, partner, mood, step, who == speaker and not choosing)
	_film(who, partner, move, str(step.get("objet", "")))
	if not partner.is_empty() and who == speaker:
		_last_other[who] = partner


## Interlocuteur de [param speaker] : le dernier qui lui a parlé, sinon le héros, sinon le
## personnage visible le plus proche.
func _partner_for(speaker: String) -> String:
	var hero := place.player.hero
	for id: String in _last_other:
		if _last_other[id] == speaker and id != speaker and not _body(id).is_empty():
			return id
	if _last_other.has(speaker) and not _body(str(_last_other[speaker])).is_empty():
		return str(_last_other[speaker])
	if speaker != hero and not _body(hero).is_empty():
		return hero
	var from := _face(speaker) if not _body(speaker).is_empty() else _face(hero)
	var best := ""
	var best_d := PARTNER_REACH
	for id in _visible_ids():
		if id == speaker or _body(id).is_empty():
			continue
		var d := _face(id).distance_to(from)
		if d < best_d:
			best = id
			best_d = d
	return best


## Postures : celui qui parle prend l'humeur et regarde son interlocuteur, qui le regarde.
func _act(who: String, partner: String, mood: String, step: Dictionary, speaking: bool) -> void:
	var posture := DialogueCut.posture_of(mood, settings)
	if speaking:
		_moods[who] = mood
	var body := _body(who)
	var pose: DialoguePose = body.get("pose")
	if pose != null:
		pose.set_posture(posture if speaking else {}, 1.0)
		if speaking:
			pose.accent(float(posture.get("accent", 0.0)))
		pose.look_at_point(_face(partner) if not partner.is_empty() else Vector3.INF)
	if not partner.is_empty():
		var other: DialoguePose = _body(partner).get("pose")
		if other != null:
			other.set_posture(DialogueCut.posture_of(str(_moods.get(partner, "")), settings), LISTENING)
			other.look_at_point(_face(who))
	var model: CharacterModel = body.get("model")
	var gesture := str(posture.get("geste", ""))
	if speaking and model != null and gesture != "" and model.entry.get("clips", {}).has(gesture):
		model.play(gesture)
		_talk_until[who] = _time + clampf(str(step.get("texte", "")).length() / LETTERS_PER_S, 0.8, 6.0)


## Cadre [param who] (face à [param partner]) selon [param move] de [DialogueCut].
func _film(who: String, partner: String, move: Dictionary, object: String = "") -> void:
	var face := _face(who)
	var other := _face(partner) if not partner.is_empty() else \
		DialogueFrame.ahead_of(face, _yaw_of(who))
	var eye_now := _current_eye()
	var kind := str(move.plan)
	var side := DialogueFrame.side_of(face, other, eye_now)
	var pose := _insert_pose(object, face) if kind == DialogueCut.INSERT else {}
	if pose.is_empty():
		kind = "rapproche" if kind == DialogueCut.INSERT else kind  # objet introuvable
		var far := float(((settings.get("plans", {}) as Dictionary).get("epaule", {}) as Dictionary).get("ecart_max", 99.0))
		if kind == "epaule" and Vector2(face.x - other.x, face.z - other.z).length() > far:
			kind = "rapproche"
		# Un acteur n'est pas forcément tourné vers son partenaire (retour de combat, PNJ fixe).
		# Le plan serré reste devant son visage ; ne pas inventer une épaule derrière son dos.
		if kind != "large":
			var ahead := DialogueFrame.ahead_of(face, _yaw_of(who))
			if (other - face).dot(ahead - face) < 0.0:
				other = ahead
				if kind == "epaule":
					kind = "rapproche"
		side = DialogueFrame.side_of(face, other, eye_now)
		pose = DialogueFrame.frame(kind, face, other, side, settings.get("plans", {}))
		pose = _unblocked(pose, face, kind, other, side)
	if bool(move.get("garde", false)) and not shot.is_empty():
		return
	var entering := shot.is_empty()
	shot = pose.merged({"plan": kind, "qui": who, "face": face}, true)
	_ensure_camera()
	if bool(move.get("coupe", false)) or reduced_motion or float(move.get("duree", 0.0)) <= 0.0:
		_from = {}
		_glide = 0.0
		_apply(shot)
	else:
		_from = _camera_pose() if not entering else _follow_pose()
		_to = shot
		_glide = float(move.duree)
		_glide_t = 0.0
		if entering:
			_apply(_from)
	_set_focus(kind, face)
	_set_key(kind, face, shot.oeil as Vector3, side)
	camera.make_current()


## Repousse la caméra devant un mur qui masquerait le visage ; si elle finit trop près, l'autre
## angle du plan rapproché.
func _unblocked(pose: Dictionary, face: Vector3, kind: String, other: Vector3, side: float) -> Dictionary:
	return DialogueClearance.solve(pose, face, kind, other, side, settings, _ray)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var space := place.get_world_3d().direct_space_state if place.is_inside_tree() else null
	if space == null:
		return {}
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var skip: Array[RID] = [place.player.get_rid()]
	var ignored: Array[Node3D] = [place.player]
	for id: String in bodies:
		ignored.append((bodies[id] as Dictionary).frame)
		var body: Variant = (bodies[id] as Dictionary).get("body")
		if body is CollisionObject3D:
			skip.append((body as CollisionObject3D).get_rid())
	query.exclude = skip
	return _sight.hit(place, from, to, space.intersect_ray(query), ignored)


func _on_finished(_scene_id: String) -> void:
	cut = null
	for id: String in bodies:
		var pose: DialoguePose = (bodies[id] as Dictionary).get("pose")
		if pose != null:
			pose.release()
		var model: CharacterModel = (bodies[id] as Dictionary).get("model")
		if model != null and _talk_until.has(id):
			model.play("idle")
	_talk_until.clear()
	_to_follow()


## Rend la main à la caméra d'exploration (en glissant, sauf mouvements réduits).
func _to_follow() -> void:
	if _key != null:
		_key.hide_shot(reduced_motion)
	if shot.is_empty() or camera == null:
		return
	shot = {}
	if reduced_motion or not place.is_inside_tree():
		_end_camera()
		return
	_from = _camera_pose()
	_glide = float((settings.get("transitions", {}) as Dictionary).get("sortie", 0.6))
	_glide_t = 0.0
	_leaving = true


func _process(delta: float) -> void:
	_time += delta
	for id: String in _talk_until.keys():
		if _time >= float(_talk_until[id]):
			_talk_until.erase(id)
			var model: CharacterModel = _body(id).get("model")
			if model != null:
				model.play("idle")
	if camera == null:
		return
	if _leaving:
		_glide_t += delta
		var k := clampf(_glide_t / maxf(_glide, 0.01), 0.0, 1.0)
		_apply(_blend(_from, _follow_pose(), k))
		if k >= 1.0:
			_end_camera()
		return
	if shot.is_empty():
		return
	# La première lecture peut encore être la pose de repos, avant le passage de l’animation.
	var shift := Vector3.ZERO
	if str(shot.plan) in DialogueCut.TIGHT and not _body(str(shot.qui)).is_empty():
		shift = _face(str(shot.qui)) - (shot.face as Vector3)
	if _glide > 0.0:
		_glide_t += delta
		var k := clampf(_glide_t / _glide, 0.0, 1.0)
		_apply(_blend(_from, _to, k), shift * k)
		if k >= 1.0:
			_glide = 0.0
		return
	_apply(shot, _breath() + shift)


func _breath() -> Vector3:
	if reduced_motion:
		return Vector3.ZERO
	var data: Dictionary = settings.get("respiration", {})
	var amp := float(data.get("amplitude", 0.0))
	var w := TAU / maxf(float(data.get("periode", 6.0)), 0.1)
	return Vector3(cos(_time * w * 0.7) * amp, sin(_time * w) * amp, 0.0)


static func _blend(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var at := ShotPlan.pose(a.oeil, a.vise, b.oeil, b.vise, k)
	at["fov"] = lerpf(float(a.fov), float(b.fov), smoothstep(0.0, 1.0, k))
	return at


func _apply(pose: Dictionary, offset: Vector3 = Vector3.ZERO) -> void:
	camera.global_position = (pose.oeil as Vector3) + offset
	if not (pose.oeil as Vector3).is_equal_approx(pose.vise):
		camera.look_at((pose.vise as Vector3) + offset)
	camera.fov = float(pose.fov)


func _ensure_camera() -> void:
	_leaving = false
	if camera != null:
		return
	var follow := place.camera_rig.camera
	camera = Camera3D.new()
	camera.name = "CameraDialogue"
	camera.near = 0.05
	camera.far = follow.far
	camera.fov = follow.fov
	place.add_child(camera)


func _end_camera() -> void:
	_leaving = false
	if place.camera_rig != null and place.camera_rig.camera != null:
		place.camera_rig.camera.make_current()
	if camera != null:
		camera.queue_free()
		camera = null


## Flou d'arrière-plan des plans serrés, aux niveaux listés dans `flou` (le haut : S24).
func _set_focus(kind: String, face: Vector3) -> void:
	var data: Dictionary = settings.get("flou", {})
	var graphics := get_node_or_null("/root/Graphics")
	var tier := str(graphics.get("tier")) if graphics != null else ""
	if not kind in DialogueCut.TIGHT or not tier in (data.get("niveaux", []) as Array):
		camera.attributes = null
		return
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = true
	attrs.dof_blur_far_distance = camera.global_position.distance_to(face) + float(data.get("derriere", 1.2))
	attrs.dof_blur_far_transition = float(data.get("fondu", 3.0))
	attrs.dof_blur_amount = float(data.get("force", 0.06))
	camera.attributes = attrs


## Lumière latérale des plans serrés (voir [DialogueKey]), aux niveaux listés dans `lumiere`.
func _set_key(kind: String, face: Vector3, eye: Vector3, side: float) -> void:
	var data: Dictionary = settings.get("lumiere", {})
	if _key == null:
		_key = DialogueKeyLight.attach(place, data)
	var graphics := get_node_or_null("/root/Graphics")
	var tier := str(graphics.get("tier")) if graphics != null else ""
	_key.show_shot(kind, face, eye, side, tier, reduced_motion)


## Pose du plan d'insert sur l'objet [param id] du lieu, vu du côté de [param face] ; vide si
## l'objet n'existe pas (le plan retombe alors sur un plan rapproché).
func _insert_pose(id: String, face: Vector3) -> Dictionary:
	var focus := DialogueInsert.focus(place.layout.data.get("props", []), id)
	if focus.is_empty():
		push_warning("Plan d'insert : objet « %s » inconnu dans %s" % [id, place.layout.id])
		return {}
	return DialogueInsert.pose(focus.centre, float(focus.hauteur), face,
		(settings.get("plans", {}) as Dictionary).get("insert", {}))


func _camera_pose() -> Dictionary:
	return {"oeil": camera.global_position,
		"vise": camera.global_position - camera.global_transform.basis.z * 3.0, "fov": camera.fov}


func _follow_pose() -> Dictionary:
	var follow := place.camera_rig.camera
	return {"oeil": follow.global_position,
		"vise": follow.global_position - follow.global_transform.basis.z * 3.0, "fov": follow.fov}


func _current_eye() -> Vector3:
	return camera.global_position if camera != null and not shot.is_empty() else place.camera_rig.camera.global_position


## Corps parlant de [param id] (héros, compagnon qui suit, personnage posé), ou {}.
func _body(id: String) -> Dictionary:
	if id.is_empty():
		return {}
	if bodies.has(id):
		var known: Dictionary = bodies[id]
		return known if is_instance_valid(known.frame) and (known.frame as Node3D).is_visible_in_tree() else {}
	var found := StagingCast.find(place, director.cast, id)
	if found.is_empty() or not (found.frame as Node3D).is_visible_in_tree():
		return {}
	if found.get("skeleton") != null:
		found["pose"] = DialoguePose.attach(found.skeleton, found.frame)
	bodies[id] = found
	return found


func _visible_ids() -> Array[String]:
	return StagingCast.visible_ids(place, director.cast)


## Visage de [param id] dans le monde (os de la tête, ou hauteur d'un volume neutre).
func _face(id: String) -> Vector3:
	var body := _body(id)
	if body.is_empty():
		return Vector3.ZERO
	return StagingCast.face_of(body, VOLUME_FACE)


func _yaw_of(id: String) -> float:
	var body := _body(id)
	if body.is_empty():
		return 0.0
	var frame: Node3D = body.frame
	var forward := -frame.global_transform.basis.z
	return atan2(-forward.x, -forward.z)
