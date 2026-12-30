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
var cut_return: bool = false
var _from: Dictionary = {}
var _to: Dictionary = {}
var _glide: float = 0.0
var _glide_t: float = 0.0
var _leaving: bool = false
var _external_cut := false # Reprendre une prise ou un combat sans glisser depuis l’exploration.
var _time: float = 0.0
var _last_other: Dictionary = {}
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
	var lighting: Dictionary = target.place.layout.data.get("dialogue_lumiere", {})
	if not lighting.is_empty():
		staging.settings = staging.settings.duplicate(true)
		(staging.settings.lumiere as Dictionary).merge(lighting, true)
	target.add_child(staging)
	target.scene_started.connect(staging._on_started)
	target.scene_finished.connect(staging._on_finished)
	target.line_presented.connect(staging._on_line)
	return staging


func _on_started(_scene_id: String) -> void:
	cut_return = false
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
	step = step.merged(step.get("plans_lieux", {}).get(place.layout.id, {}), true)
	var choosing := StoryScene.kind_of(step) == "choix"
	var hero := place.player.hero
	var speaker := hero if choosing else str(step.get("dit", ""))
	var visual := str(step.get("cible_visuelle", ""))
	var introduced := PartyFollowers.focus_in(place, visual if not visual.is_empty() else speaker)
	var silent := StageDirection.covers(str(step.get("texte", "")))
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
	if not choosing and not visual.is_empty() and not _body(visual).is_empty():
		who = visual
		partner = ""
	if who.is_empty():
		_to_follow()
		return
	var plan := str(step.get("plan", ""))
	if introduced and plan.is_empty(): plan = "rapproche"
	var move := DialogueLens.line_move(cut.choice(who, not partner.is_empty()) if choosing and plan.is_empty() else \
		cut.next_line(who, mood, not partner.is_empty(), plan), step)
	for talking: String in _talk_until.keys():
		if talking != who or silent:
			_talk_until.erase(talking)
			DialogueGesture.rest(_body(talking))
	_act(who, partner, mood, step, who == speaker and not choosing and not silent)
	if who == visual and who != speaker:
		var face := FaceLife.of(_body(who).get("frame"))
		if face != null: face.feel(mood)
	_film(who, partner, move, str(step.get("objet", "")), bool(step.get("garde_objet", false)))
	if introduced and camera != null:
		_glide = 0.0  # Une coupe cache le changement de suiveur entre les deux répliques.
		_apply(shot)
	if not partner.is_empty() and who == speaker and not silent:
		_last_other[who] = partner
		_last_other[partner] = who


## Interlocuteur de [param speaker] : le dernier qui lui a parlé, sinon le héros, sinon le
## personnage visible le plus proche.
func _partner_for(speaker: String) -> String:
	var hero := place.player.hero
	# Mémorisé dans les deux sens : on répond au dernier qui nous a parlé,
	# pas au premier acteur rencontré dans l'ordre d'insertion du dictionnaire.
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
	_set_voice(FaceLife.of(body.get("frame")) if speaking else null)
	if _voice != null:
		_voice.feel(mood)
		_voice.look(_face(partner) if not partner.is_empty() else Vector3.INF)
	var pose: DialoguePose = body.get("pose")
	if pose != null and not DialogueGesture.owns_pose(body):
		pose.set_posture(posture if speaking else {}, 1.0)
		if speaking:
			pose.accent(float(posture.get("accent", 0.0)))
		pose.look_at_point(_face(partner) if not partner.is_empty() else Vector3.INF)
	if not partner.is_empty():
		var other: DialoguePose = _body(partner).get("pose")
		if other != null and not DialogueGesture.owns_pose(_body(partner)):
			other.set_posture(DialogueCut.posture_of(str(_moods.get(partner, "")), settings), LISTENING)
			other.look_at_point(_face(who))
		var listener := FaceLife.of(_body(partner).get("frame"))
		if listener != null:
			listener.feel(str(_moods.get(partner, "")), LISTENING)
			listener.look(_face(who))
	var model: CharacterModel = body.get("model")
	var gesture := str(step.get("geste", posture.get("geste", "")))
	var animated := speaking and model != null and not model.has_meta("garde_pose") and not model.has_meta("marche_scene3d")
	if animated and step.has("geste") and gesture.is_empty():
		_talk_until.erase(who)
		DialogueGesture.rest(body)
	elif animated and gesture != "" and model.entry.get("clips", {}).has(gesture):
		DialogueGesture.speak(model, gesture, who)
		_talk_until[who] = _time + clampf(str(step.get("texte_visible", step.get("texte", ""))).length() / LETTERS_PER_S, 0.8, 6.0)

func _set_voice(face: FaceLife) -> void:
	if is_instance_valid(_voice):
		_voice.talking = false
	_voice = face


## Cadre [param who] (face à [param partner]) selon [param move] de [DialogueCut].
func _film(who: String, partner: String, move: Dictionary, object: String = "", keep_object: bool = false) -> void:
	var face := _face(who)
	var other := _face(partner) if not partner.is_empty() else DialogueFrame.ahead_of(face, _yaw_of(who))
	var kind := str(move.plan)
	if keep_object and kind == DialogueCut.INSERT and shot.get("plan") == DialogueCut.INSERT \
			and not object.is_empty() and shot.get("objet") == object and camera != null and camera.current:
		shot.merge({"qui": who, "face": face}, true)
		return
	var side := DialogueFrame.side_of(face, other, _current_eye())
	var pose := DialogueLens.insert_pose(place, settings, object, face) if kind == DialogueCut.INSERT else {}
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
		pose = DialogueLens.line_frame(_unblocked(pose, face, kind, other, side), face, other, kind, move)
	if bool(move.get("garde", false)) and not shot.is_empty() and camera != null and camera.current and (kind != DialogueCut.INSERT or str(shot.get("objet", "")) == object):
		return
	if _external_cut: move = move.merged({"coupe":true}, true)
	_external_cut = false
	var entering := shot.is_empty()
	shot = pose.merged({"plan": kind, "qui": who, "face": face, "objet": object}, true)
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
	_set_key(kind, face, shot.oeil as Vector3, side)
	camera.make_current()


## Repousse la caméra devant un mur qui masquerait le visage ; si elle finit trop près, l'autre
## angle du plan rapproché.
func _unblocked(pose: Dictionary, face: Vector3, kind: String, other: Vector3, side: float) -> Dictionary:
	return DialogueLens.clear_above_ground(place, pose, face, kind, other, side, settings, _ray)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	return DialogueLens.ray(place, bodies, _sight, from, to)


func _on_finished(_scene_id: String) -> void:
	cut = null
	_set_voice(null)
	for id: String in bodies:
		var frame: Variant = (bodies[id] as Dictionary).get("frame")
		# Une rencontre peut avoir retiré un acteur entre deux répliques.
		if not is_instance_valid(frame):
			continue
		var face := FaceLife.of(frame) if is_instance_valid(frame) else null
		if face != null:
			face.feel("")
			face.look(Vector3.INF)
		var pose: DialoguePose = (bodies[id] as Dictionary).get("pose")
		if pose != null:
			pose.release()
		if _talk_until.has(id):
			DialogueGesture.rest(bodies[id])
	_talk_until.clear()
	PartyFollowers.focus_in(place, "")
	_to_follow()

## Rend la main à la caméra d'exploration (en glissant, sauf mouvements réduits).
func _to_follow() -> void:
	if _key != null:
		_key.hide_shot(reduced_motion)
	if shot.is_empty() or camera == null:
		return
	shot = {}
	if reduced_motion or cut_return or not place.is_inside_tree():
		_end_camera()
		return
	_from = _camera_pose()
	_glide = float((settings.get("transitions", {}) as Dictionary).get("sortie", 0.6))
	_glide_t = 0.0
	_leaving = true


## Une prise ou un combat possède maintenant la caméra ; ne pas lui rendre l'exploration en fin de glissé.
func suspend_camera() -> void:
	_external_cut = true
	_leaving = false
	_glide = 0.0
	if camera != null: camera.current = false


func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(_voice):
		_voice.talking = director.panel.visible and not director.panel.is_waiting()
	for id: String in _talk_until.keys():
		if _time >= float(_talk_until[id]):
			_talk_until.erase(id)
			DialogueGesture.rest(_body(id))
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
	return StagingCast.cached(place, director.cast, bodies, id)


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
