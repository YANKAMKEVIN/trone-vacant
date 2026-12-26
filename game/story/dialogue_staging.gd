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
var _business: DialogueBusiness = DialogueBusiness.new()
var _partners: DialoguePartners = DialoguePartners.new(_last_other)
var _talk_until: Dictionary = {}
var _moods: Dictionary = {}
## Visage de qui parle ([FaceLife]) : sa bouche suit les mots qui s'écrivent.
var _voice: FaceLife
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
	_business.clear()
	bodies.clear()
	_last_other.clear()
	_talk_until.clear()
	_moods.clear()
	_leaving = false
	reduced_motion = Settings.values.switch("mouvements_reduits") if Settings.values != null else false


## Plan fixe d'ouverture d'une scène (`ouverture`), pendant que le nom du lieu est seul.
func show_opening(framing: Dictionary) -> void:
	var pose := DialogueInsert.fixed(framing, {})
	if pose.is_empty():
		return
	shot = pose.merged({"plan": "ouverture", "qui": "", "face": pose.vise})
	_ensure_camera()
	_apply(shot)
	camera.make_current()


## Une réplique ou un choix est montré : plan, posture et regard.
func _on_line(step: Dictionary) -> void:
	if cut == null or place == null or place.player == null:
		return
	_business.apply(place, director.cast, step)
	var choosing := StoryScene.kind_of(step) == "choix"
	var hero := place.player.hero
	var speaker := hero if choosing else str(step.get("dit", ""))
	var mood := DialogueCut.NEUTRAL if choosing else DialogueCut.mood_of(step, settings)
	var who := speaker if not _body(speaker).is_empty() else ""
	# Deux PNJ peuvent se parler sans s’adresser au héros témoin.
	var partner := str(step.get("interlocuteur", ""))
	if partner == speaker or _body(partner).is_empty():
		partner = _partners.find(speaker, hero, _visible_ids(), _has_body, _face, PARTNER_REACH)
	# « hors_champ » : l'image ne montre pas ce que dit le texte (à terre, sans clip).
	var unseen := bool(step.get("hors_champ", false))
	if choosing and unseen:
		partner = ""
	if who.is_empty() or (unseen and speaker != hero):
		# Voix hors champ : on filme celui qui écoute (le héros), sans geste.
		who = partner if not partner.is_empty() else (hero if not _body(hero).is_empty() else "")
		partner = ""
	if who.is_empty():
		_to_follow()
		return
	var move := cut.choice(who, not partner.is_empty(), str(step.get("plan", ""))) if choosing and not step.has("cadrage") else \
		cut.next_line(who, mood, not partner.is_empty(),
			DialogueCut.INSERT if choosing else str(step.get("plan", "")))
	if bool(step.get("se_tourne", false)) and not partner.is_empty():
		StagingCast.turn(_body(who), _face(partner))
		StagingCast.turn(_body(partner), _face(who))
	_act(who, partner, mood, str(move.plan), step, who == speaker and not choosing)
	_film(who, partner, move, step)
	if not partner.is_empty() and who == speaker:
		_partners.remember(who, partner)


## Postures : celui qui parle prend l'humeur et regarde son interlocuteur, qui le regarde.
func _act(who: String, partner: String, mood: String, kind: String, step: Dictionary,
		speaking: bool) -> void:
	if _business.is_down(who):
		_set_voice(FaceLife.of(_body(who).get("frame")) if speaking else null)
		return
	var posture := DialogueCut.posture_for(mood, kind, settings)
	if speaking:
		_moods[who] = mood
	var body := _body(who)
	_set_voice(FaceLife.of(body.get("frame")) if speaking else null)
	if _voice != null:
		_voice.feel(mood)
		_voice.look(_face(partner) if not partner.is_empty() else Vector3.INF)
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
		var listener := FaceLife.of(_body(partner).get("frame"))
		if listener != null:
			listener.feel(str(_moods.get(partner, "")), LISTENING)
			listener.look(_face(who))
	var model: CharacterModel = body.get("model")
	# « geste » d'une réplique : celui de l'humeur ne convient pas toujours ("" : bras au repos).
	var gesture := str(step.get("geste", posture.get("geste", "")))
	if speaking and model != null and step.has("geste") and gesture == "":
		model.play("idle")
	if speaking and model != null and gesture != "" and model.entry.get("clips", {}).has(gesture):
		model.play(gesture)
		_talk_until[who] = _time + clampf(str(step.get("texte", "")).length() / LETTERS_PER_S, 0.8, 6.0)


func _set_voice(face: FaceLife) -> void:
	if is_instance_valid(_voice):
		_voice.talking = false
	_voice = face


## Cadre [param who] (face à [param partner]) selon [param move] de [DialogueCut].
func _film(who: String, partner: String, move: Dictionary, step: Dictionary) -> void:
	var face := _face(who)
	var other := _face(partner) if not partner.is_empty() else DialogueFrame.ahead_of(face, _yaw_of(who))
	var kind := str(move.plan)
	var side := DialogueFrame.side_of(face, other, _current_eye())
	# Un « cadrage » écrit vaut pour n'importe quel plan (plongée, choix).
	var written := kind == DialogueCut.INSERT or step.has("cadrage")
	var pose := DialogueLens.insert_pose(place, settings, step, face) if written else {}
	if pose.is_empty():
		kind = "rapproche" if kind == DialogueCut.INSERT else kind  # objet introuvable
		var far := float(((settings.get("plans", {}) as Dictionary).get("epaule", {}) as Dictionary).get("ecart_max", 99.0))
		if kind == "epaule" and Vector2(face.x - other.x, face.z - other.z).length() > far:
			kind = "rapproche"
		# Acteur pas forcément tourné vers son partenaire : le plan serré reste devant son visage.
		if kind != "large":
			var ahead := DialogueFrame.ahead_of(face, _yaw_of(who))
			if (other - face).dot(ahead - face) < 0.0:
				other = ahead
				if kind == "epaule":
					kind = "rapproche"
		side = DialogueFrame.side_of(face, other, _current_eye())
		pose = DialogueFrame.frame(kind, face, other, side, settings.get("plans", {}))
		pose = _unblocked(pose, face, kind, other, side)
	if bool(move.get("garde", false)) and not shot.is_empty() and not step.has("cadrage"):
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
	DialogueLens.set_focus(self, camera, settings, kind, face)
	# Un plan fixe écrit peut garder la lumière du visage de qui parle.
	var lit := str(pose.get("lumiere", ""))
	_set_key(lit if lit != "" else kind, face, shot.oeil as Vector3, side)
	camera.make_current()


## Repousse la caméra devant un mur qui masquerait le visage ; si elle finit trop près, l'autre
## angle du plan rapproché.
func _unblocked(pose: Dictionary, face: Vector3, kind: String, other: Vector3, side: float) -> Dictionary:
	return DialogueClearance.solve(pose, face, kind, other, side, settings, _ray)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	return DialogueLens.ray(place, bodies, _sight, from, to)


func _on_finished(_scene_id: String) -> void:
	cut = null
	_business.clear()
	_set_voice(null)
	for id: String in bodies:
		var frame: Variant = (bodies[id] as Dictionary).get("frame")
		var face := FaceLife.of(frame) if is_instance_valid(frame) else null
		if face != null:
			face.feel("")
			face.look(Vector3.INF)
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
	if is_instance_valid(_voice):
		_voice.talking = director.panel.visible and not director.panel.is_waiting()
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
		_apply(DialogueLens.blend(_from, _follow_pose(), k))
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
		_apply(DialogueLens.blend(_from, _to, k), shift * k)
		if k >= 1.0:
			_glide = 0.0
		return
	_apply(shot, DialogueLens.breath(settings, _time, reduced_motion) + shift)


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


## Lumière latérale des plans serrés (voir [DialogueKey]), aux niveaux listés dans `lumiere`.
func _set_key(kind: String, face: Vector3, eye: Vector3, side: float) -> void:
	var data: Dictionary = settings.get("lumiere", {})
	if _key == null:
		_key = DialogueKeyLight.attach(place, data)
	var graphics := get_node_or_null("/root/Graphics")
	var tier := str(graphics.get("tier")) if graphics != null else ""
	_key.show_shot(kind, face, eye, side, tier, reduced_motion)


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


func _has_body(id: String) -> bool:
	return not _body(id).is_empty()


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
