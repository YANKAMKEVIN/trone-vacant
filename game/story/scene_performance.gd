class_name ScenePerformance
extends Node
## Jeu des acteurs dans le vrai lieu, avant une réplique : trajectoires, poses et silence.
## Aucun double de personnage. Passer et mouvements réduits rejoignent le même tableau final.
## Les poses finales restent jusqu'à la fin de la scène (Massamba ne se redresse pas pour parler).

signal finished

const PATH := "res://data/regions/savanes_interpretation.json"
const STORY_PATH := "res://data/recit/interpretation_3d.json"
const TABLEAU_FLAG := "recit.tableau3d"
var place: Place
var spec: Dictionary
var id: String
var camera: Camera3D
var time: float = 0.0
var beat: int = -1
var beat_time: float = 0.0
var playing: bool = false
var actors: Dictionary = {}
var instant: bool = false
var witnesses: Dictionary = {}
var hero: Dictionary = {}
var lids_before: Dictionary = {}
var objects: Dictionary = {}


static func play(d: StoryDirector, key: String, restore_only: bool = false) -> bool:
	if not d.host.casts_3d():
		return false
	var data: Dictionary = DataFile.load_dict(PATH).get("scenes", {}).get(key, {})
	if data.is_empty():
		data = DataFile.load_dict(STORY_PATH).get("scenes", {}).get(key, {})
	elif not RegionStory.active(d.host.state.flags):
		return false
	if data.is_empty():
		return false
	if not bool(data.get("lieux", {}).get(d.place.layout.id, {}).get("actif", data.get("actif", true))): return false
	if data.get("heros", {}).has(d.place.player.hero):
		for old: Node in d.place.get_children():
			if old is ScenePerformance and not old.hero.is_empty():
				old._release_hero()
				if old.actors.is_empty() and old.witnesses.is_empty(): old.free()
	var take := ScenePerformance.new()
	take.name = "Interpretation"
	take.place = d.place
	take.spec = data.duplicate(true)
	take.spec.merge(take.spec.get("lieux", {}).get(d.place.layout.id, {}), true)
	preload("res://game/story/performance_dynamic_cast.gd").resolve(take.spec, d.host.state.flags, d.place)
	preload("res://game/story/performance_actor_handoff.gd").release_previous(d.place, take.spec)
	take.id = key
	take.instant = restore_only
	d.place.add_child(take)
	await take.run()
	var shown := not take.instant and take.time >= float(take.spec.duree)
	if bool(data.get("ephemere", false)): take.queue_free()
	return shown


## Une sauvegarde après le geste reprend son tableau, sans rejouer la prise ni ses effets.
static func restore(d: StoryDirector, scene_id: String) -> void:
	preload("res://game/story/performance_restore.gd").run(d, scene_id)

static func forget(d: StoryDirector, scene_id: String) -> void:
	var saved: Variant = d.host.state.flags.get(TABLEAU_FLAG, {})
	if saved is Dictionary and str(saved.get("scene", "")) == scene_id:
		d.host.state.flags.erase(TABLEAU_FLAG)

func run() -> void:
	place.story.title.hide_now()
	place.story.subtitle.hide_now()
	place.story.cast.refresh()
	if place.followers != null: place.followers.refresh(false)
	_insert_marks()
	for who: String in spec.get("acteurs", {}):
		var body := StagingCast.find(place, place.story.cast, who)
		if body.get("model") == null and place.followers != null: body = place.followers.hold(who)
		var model: CharacterModel = body.get("model")
		if model == null or body.get("body") == null:
			continue
		if bool(spec.get("debut_acteurs_courant", false)):
			var first: Dictionary = spec.acteurs[who][0]
			first.position = [body.body.position.x, body.body.position.z]
			first.yaw = rad_to_deg(body.body.rotation.y)
		var pose := PerformancePose.attach(model)
		if pose == null:
			continue
		pose.grounded = bool(spec.get("pieds_au_sol", {}).get(who, false))
		actors[who] = {"body": body.body, "model": model, "pose": pose,
			"life": model.life.external if model.life != null else -1.0}
		model.set_meta("garde_pose", true)
		model.play("idle")
		if model.life != null:
			model.life.external = 0.0
		var weapon := str(spec.get("armes", {}).get(who, ""))
		if not weapon.is_empty():
			BattleEquipment.equip(body.body, weapon, who)
	if spec.get("heros", {}).has(place.player.hero):
		if bool(spec.get("debut_heros_courant", false)):
			preload("res://game/story/performance_hero_path.gd").prepare(place, spec)
		var model := place.player.model
		var pose := PerformancePose.attach_skeleton(model.skeleton, model)
		if pose != null:
			hero = {"pose":pose, "model":model, "physics":place.player.is_physics_processing(),
				"life":model.life.external if model.life != null else -1.0, "time":0.0}
			place.player.set_physics_process(false)
			model.set_meta("garde_pose", true)
			if model.life != null: model.life.external = 0.0
			for side: String in spec.get("contacts_heros", {}).get(place.player.hero, {}):
				pose.contacts[side] = _binding(spec.contacts_heros[place.player.hero][side])
	for who: String in spec.get("temoins", {}):
		var witness := StagingCast.find(place, place.story.cast, who)
		var face := FaceLife.of(witness.get("frame"))
		if face != null:
			witnesses[who] = face
			if spec.temoins[who].has("yeux_fermes"): lids_before[who] = face.closed_lids
	for who: String in actors:
		(actors[who].pose as PerformancePose).open_palms.assign(spec.get("paumes_ouvertes", {}).get(who, []))
		var contacts: Dictionary = spec.get("contacts", {}).get(who, {})
		for side: String in contacts:
			(actors[who].pose as PerformancePose).contacts[side] = _binding(contacts[side])
	place.story.scene_finished.connect(_scene_done, CONNECT_ONE_SHOT)
	if instant or not place.shots_enabled or Settings.values.switch("mouvements_reduits"):
		settle()
		return
	camera = Camera3D.new()
	camera.name = "CameraJeu"
	camera.far = place.camera_rig.camera.far
	camera.near = 0.05
	add_child(camera)
	# Rebond doux des feux sur les corps seulement : pas de nouvelle ombre ni de décor surexposé.
	var fill := OmniLight3D.new()
	fill.light_color = Color("ffd9b2")
	fill.light_energy = float(spec.get("appoint", 0.65))  # `appoint` : un corps resté dans l'ombre du décor
	fill.light_specular = 0.0
	fill.omni_range = 6.0
	fill.light_cull_mask = CharacterModel.CHARACTER_LAYER
	fill.position = Vector3(0, 0.4, -0.5)
	camera.add_child(fill)
	if place.story.staging != null: place.story.staging.suspend_camera()
	playing = true
	_apply(0.0)
	camera.make_current()
	await finished


func _process(delta: float) -> void:
	if not playing:
		return
	time = minf(time + delta, float(spec.duree))
	_apply(time)
	if time >= float(spec.duree):
		settle()


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	var tap := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	tap = tap or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
	if tap or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		settle()


func settle() -> void:
	_apply(float(spec.duree))
	if place.story.runner != null and not bool(spec.get("ephemere", false)) and not bool(spec.get("persistant", false)):
		place.state.flags[TABLEAU_FLAG] = {"scene": place.story.runner.scene.id, "prise": id}
	if not hero.is_empty():
		place.state.position = place.player.position
		place.state.yaw = place.player.facing
	if bool(spec.get("libere_heros_apres", false)): _release_hero()
	if bool(spec.get("libere_acteurs_apres", false)): preload("res://game/story/performance_actor_handoff.gd").release_all(self)
	var was_playing := playing
	playing = false
	beat = -1
	# Une réplique a pu prendre la caméra pendant la prise : on ne la lui retire pas.
	var held := camera == null or camera.current or get_viewport() == null or get_viewport().get_camera_3d() == null
	if camera != null:
		camera.queue_free()
		camera = null
	if held: place.camera_rig.camera.make_current()
	if was_playing:
		finished.emit()


func _apply(at: float) -> void:
	_apply_hero(at)
	for who: String in actors:
		var frames: Array = spec.acteurs[who]
		var sample := _sample(frames, at)
		var actor: Dictionary = actors[who]
		var body := actor.body as Node3D
		var p: Array = sample.position
		# `hauteurs` : un siège, une estrade que le sol du lieu ne connaît pas.
		body.position = Vector3(p[0], place.layout.ground_y(p[0], p[1]) + float(spec.get("hauteurs", {}).get(who, 0.0)), p[1])
		body.rotation.y = deg_to_rad(float(sample.yaw))
		(actor.pose as PerformancePose).angles = sample.pose
		(actor.pose as PerformancePose).breath = float(sample.get("souffle", 0.0))
		var pose := actor.pose as PerformancePose
		pose.contact_weight = float(sample.get("contact", 0.0))
		pose.focus = _binding({"acteur": str(sample.get("regard", "")), "os": "Head"})
		var face := FaceLife.of(actor.model)
		if face != null:
			face.feel(str(sample.get("humeur", "")), float(sample.get("expression", 0.75)))
			if pose.focus_point != Vector3.INF: face.look(pose.focus_point)
		var walking := bool(sample.get("marche", false)) and at < float(spec.duree)
		if not _clip(actor.model, sample):
			var gait := str(spec.get("allures", {}).get(who, "walk"))
			if not (actor.model as CharacterModel).entry.get("clips", {}).has(gait): gait = "walk"
			(actor.model as CharacterModel).play(gait if walking else "idle")
			if not walking and spec.get("repos_fixe", {}).has(who):
				var player: AnimationPlayer = actor.model.player
				var idle: String = str(actor.model.entry.get("clips", {}).get("idle", ""))
				if player.has_animation(idle): player.play(idle, 0.0)
				player.seek(float(spec.repos_fixe[who]), true)
				player.advance(0.0)
				player.pause()
		var normal_speed := 1.25 * (actor.model as CharacterModel).height() / 1.74
		# Allure de la foulée mesurée sur le clip existant, quand elle est connue.
		normal_speed = maxf(0.1, float(spec.get("vitesses_marche", {}).get(who, normal_speed)))
		(actor.model as CharacterModel).player.speed_scale = clampf(float(sample.vitesse) / normal_speed, 0.15, 2.0) if walking else 1.0
	for who: String in witnesses:
		var face := witnesses[who] as FaceLife
		var mood: Dictionary = spec.temoins[who]
		face.feel(str(mood.get("humeur", "")), 0.85)
		if lids_before.has(who):
			var start := float(mood.get("debut_yeux", 0.0))
			var close := smoothstep(start, start + maxf(.001, float(mood.get("duree_yeux", .4))), at)
			face.closed_lids = lerpf(float(lids_before[who]), float(mood.yeux_fermes), close)
		var target := StagingCast.find(place, place.story.cast, str(mood.get("regard", "")))
		if not target.is_empty(): face.look(StagingCast.face_of(target, 1.48))
	preload("res://game/story/performance_objects.gd").update(self, at)
	if camera == null:
		return
	var elapsed := 0.0
	for i in (spec.plans as Array).size():
		var shot: Dictionary = spec.plans[i]
		if at <= elapsed + float(shot.duree) or i == (spec.plans as Array).size() - 1:
			beat = i
			beat_time = at - elapsed
			var k := smoothstep(0.0, float(shot.duree), beat_time)
			camera.position = _world(shot.de).lerp(_world(shot.get("a", shot.de)), k)
			var aim := _focus(shot, k)
			var offset: Array = shot.get("decalage_oeil", [])
			if offset.size() == 3:
				camera.position = aim + Vector3(offset[0], offset[1], offset[2])
			camera.look_at(aim)
			camera.fov = float(shot.get("champ", 40.0))
			break
		elapsed += float(shot.duree)


## Réemploie un clip du dépôt au temps de la prise, sans le rejouer entre deux images.
func _clip(model: CharacterModel, sample: Dictionary) -> bool:
	var usage := str(sample.get("clip", ""))
	if usage.is_empty(): return false
	var clip := CombatClips.LIBRARY + "/" + CombatClips.clip_of(usage)
	if not model.player.has_animation(clip): return false
	if model.player.current_animation != clip: model.player.play(clip, 0.0)
	var length := model.player.get_animation(clip).length
	var time := length if bool(sample.get("clip_end", false)) else minf(float(sample.clip_time) * float(sample.clip_speed), length)
	model.player.seek(time, true)
	model.player.advance(0.0)
	model.player.pause()
	return true


func _focus(shot: Dictionary, k: float) -> Vector3:
	var who := str(shot.get("acteur_vise", ""))
	var face := Vector3.INF
	if actors.has(who):
		face = (actors[who].pose as PerformancePose).last_face
	elif not hero.is_empty() and who == place.player.hero:
		face = (hero.pose as PerformancePose).last_face
	elif not who.is_empty():
		var body := StagingCast.find(place, place.story.cast, who)
		if not body.is_empty(): face = StagingCast.face_of(body, 1.48)
	if face != Vector3.INF:
		var shift: Array = shot.get("decalage_vise", [0, -0.08, 0])
		return place.to_local(face) + Vector3(shift[0], shift[1], shift[2])
	return _world(shot.regard).lerp(_world(shot.get("regard_fin", shot.regard)), k)


## La trajectoire reste celle de la prise, sans doubler le corps ni déplacer les suiveurs.
func _apply_hero(at: float) -> void:
	if hero.is_empty(): return
	var sample := _sample(spec.heros[place.player.hero], at)
	var model: KameModel = hero.model
	var point: Array = sample.position
	place.player.position = Vector3(point[0], place.layout.ground_y(point[0], point[1]), point[1])
	place.player.set_facing(deg_to_rad(float(sample.yaw)))
	var walking := bool(sample.marche) and at < float(spec.duree)
	model.animate(float(sample.vitesse) if walking else 0.0, 0.0, maxf(0.0, at - float(hero.time)))
	if model.life != null: model.life.external = 0.0
	hero.time = at
	var pose: PerformancePose = hero.pose
	pose.angles = sample.pose
	pose.breath = float(sample.souffle)
	pose.contact_weight = float(sample.contact)
	pose.focus = _binding(spec.get("regards_heros", {}).get(place.player.hero, {"acteur":str(sample.regard), "os":"Head"}))
	preload("res://game/story/performance_hero_face.gd").update(self, sample)


func _sample(frames: Array, at: float) -> Dictionary:
	var from: Dictionary = frames[0]
	var to: Dictionary = frames.back()
	for i in range(1, frames.size()):
		if at <= float(frames[i].temps):
			from = frames[i - 1]
			to = frames[i]
			break
	var k := smoothstep(float(from.temps), maxf(float(to.temps), float(from.temps) + 0.001), at)
	var a: Dictionary = spec.get("poses", {}).get(str(from.get("pose", "")), {})
	var b: Dictionary = spec.get("poses", {}).get(str(to.get("pose", "")), {})
	var poses := {}
	var bones := a.keys()
	for bone in b:
		if not bone in bones: bones.append(bone)
	for bone: String in bones:
		var aa: Array = a.get(bone, [0, 0, 0])
		var bb: Array = b.get(bone, [0, 0, 0])
		poses[bone] = [lerpf(aa[0], bb[0], k), lerpf(aa[1], bb[1], k), lerpf(aa[2], bb[2], k)]
	var p := Vector2(from.position[0], from.position[1]).lerp(Vector2(to.position[0], to.position[1]), k)
	var u := clampf((at - float(from.temps)) / maxf(float(to.temps) - float(from.temps), 0.001), 0.0, 1.0)
	var speed := Vector2(from.position[0], from.position[1]).distance_to(Vector2(to.position[0], to.position[1])) \
		/ maxf(float(to.temps) - float(from.temps), 0.001) * 6.0 * u * (1.0 - u)
	return {"position": [p.x, p.y], "yaw": rad_to_deg(lerp_angle(deg_to_rad(from.yaw), deg_to_rad(to.yaw), k)),
		"pose": poses, "souffle": lerpf(float(from.get("souffle", 0)), float(to.get("souffle", 0)), k),
		"contact": lerpf(float(from.get("contact", 0.0)), float(to.get("contact", 0.0)), k),
		"humeur": str(to.get("humeur", "")), "expression": float(to.get("expression", 0.75)),
		"regard": str(from.get("regard", to.get("regard", ""))),
		"clip": str(from.get("clip", "")), "clip_time": maxf(0.0, at - float(from.temps)),
		"clip_speed": maxf(0.1, float(from.get("clip_vitesse", 1.0))),
		"clip_end": bool(to.get("clip_fin", false)) if u >= 1.0 else bool(from.get("clip_fin", false)),
		"marche": speed > 0.1, "vitesse": speed}


## Repères temporaires d’un geste : l’insert suit la dalle visée et disparaît avec la prise.
func _insert_marks() -> void:
	if spec.get("inserts", {}).is_empty(): return
	var marks := Node3D.new()
	marks.name = "Reperes"
	add_child(marks)
	for key: String in spec.inserts:
		var entry: Dictionary = spec.inserts[key]
		var marker := Marker3D.new()
		marker.name = key
		marker.position = _world(entry.point)
		marker.set_meta("size", Vector3(.4, float(entry.get("hauteur", .1)), .4))
		marker.set_meta("geste_insert", true)
		if entry.has("de"):
			marker.set_meta("camera_insert", {"oeil":place.to_global(_world(entry.de)), "vise":place.to_global(_world(entry.point)), "fov":float(entry.get("champ", 43))})
		marks.add_child(marker)


func _binding(data: Dictionary) -> Dictionary:
	if data.has("point"):
		return {"point":place.to_global(_world(data.point)), "coude_serre":bool(data.get("coude_serre",false)), "paume_sol":bool(data.get("paume_sol", false)), "doigts_etendus":bool(data.get("doigts_etendus", false))}
	var body := StagingCast.find(place, place.story.cast, str(data.get("acteur", "")))
	var offset: Array = data.get("decalage", [0, 0, 0])
	return {"skeleton": body.get("skeleton"), "os": str(data.get("os", "Head")), "repere": str(data.get("repere", "monde")),
		"decalage": Vector3(offset[0], offset[1], offset[2]), "paume": bool(data.get("paume", false)), "doigts_paralleles":bool(data.get("doigts_paralleles",false)),
		"paume_surface":bool(data.get("paume_surface",false)), "doigts_etendus":bool(data.get("doigts_etendus",false)),
		"normale":Vector3(data.get("normale",[0,1,0])[0],data.get("normale",[0,1,0])[1],data.get("normale",[0,1,0])[2]),
		"vers": str(data.get("vers", "")), "part": float(data.get("part", .5)), "coude_serre": bool(data.get("coude_serre", false))}


func _world(p: Array) -> Vector3:
	return Vector3(p[0], place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])


func _scene_done(_key: String) -> void:
	if not bool(spec.get("persistant",false)): queue_free()


func _release_hero() -> void:
	if not hero.is_empty():
		preload("res://game/story/performance_hero_face.gd").release(self)
		preload("res://game/story/performance_heal.gd").release(self)
		if is_instance_valid(hero.pose): hero.pose.free()
		if is_instance_valid(place.player):
			place.player.set_physics_process(bool(hero.physics))
		if is_instance_valid(hero.model):
			var model: KameModel = hero.model
			model.remove_meta("garde_pose")
			if model.life != null: model.life.external = hero.life
	hero.clear()


func _exit_tree() -> void:
	_release_hero()
	for who: String in witnesses:
		var face: FaceLife = witnesses[who]
		if is_instance_valid(face):
			if lids_before.has(who): face.closed_lids = float(lids_before[who])
			face.look(Vector3.INF)
			face.feel("")
	preload("res://game/story/performance_actor_handoff.gd").release_all(self, true)
