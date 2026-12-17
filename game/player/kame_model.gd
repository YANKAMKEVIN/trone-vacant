class_name KameModel
extends Node3D
## Le corps visible de Kamé : le modèle peint, rigué par Mixamo, et ses animations de
## déplacement mélangées par [Locomotion]. Le joueur lui donne sa vitesse au sol et sa vitesse
## de virage ([method animate]) ; le modèle ne décide de rien d'autre.
##
## Arbre d'animation : repos ─┐
##                     marche → seek_walk ─┐ run ─┘→ move → sortie
##                     course → seek_run ──┘
##                     clip d'exploration → seek_gest ─→ gest (par-dessus move)
## Marche et course sont lues au temps exact de la phase commune (pas de glissement des pieds).

## Couche de rendu des personnages (en plus de la couche 1) : la lumière de personnage
## n'éclaire qu'elle.
const CHARACTER_LAYER: int = 2

var loco: Locomotion = Locomotion.load_default()
var phase: float = 0.0
var lean: float = 0.0
## Bascule avant / arrière (radians, autour de x) : poids du corps quand il accélère ou freine.
var pitch: float = 0.0
var _last_speed: float = 0.0
## Voile de vent du plané (créé au premier vol).
var _wind: CPUParticles3D
## Fichier chargé : le modèle de la locomotion ou sa version `_haut` ([method CharacterModel.resolve]).
var model_path: String = ""
var model: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
var tree: AnimationTree
## Pieds droits en mouvement ([FootAligner]) ; null si désactivé dans les données.
var feet: FootAligner
## Souffle et tête flottante à l'arrêt ([IdleLife]) ; null sans os Mixamo.
var life: IdleLife
var _original_active: bool = false
var battle_guard: bool = false
var _pivot: Node3D
## Ressorts des vêtements (pagne, écharpe : [SecondaryMotion]), ou null.
var tissues: SpringBoneSimulator3D
## Vrai si la charte des peaux habille ce corps ([SkinLook]).
var skinned: bool = false
## Clips d'exploration reçus ([ExplorationClips]) ; 0 : mouvements de remplacement.
var clip_count: int = 0
## Clip d'exploration joué par-dessus le déplacement ("" : aucun) et son poids (0 → 1).
var clip_playing: String = ""
var clip_weight: float = 0.0
## Poids de la nage (0 : hors de l'eau) et temps des clips de nage.
var swim_weight: float = 0.0
var _stroke: float = 0.0
var _swim_time: float = 0.0
var _tread_time: float = 0.0


func _ready() -> void:
	_pivot = Node3D.new()
	_pivot.name = "Inclinaison"
	add_child(_pivot)
	model_path = CharacterModel.resolve(str(loco.data.get("model", "")))
	var scene: PackedScene = load(model_path)
	model = scene.instantiate()
	model.name = "Modele"
	model.rotation.y = deg_to_rad(float(loco.data.get("yaw_offset_deg", 0.0)))
	_pivot.add_child(model)
	player = model.find_children("*", "AnimationPlayer", true, false)[0]
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mesh.set_layer_mask_value(CHARACTER_LAYER, true)
	CombatClips.attach(player, skeleton)
	# Personnage du modèle (Kamé, ou Sika avec le modèle d'Alma) : nom du fichier.
	var look_id := str(loco.data.get("model", "")).get_file().get_basename()
	player.set_meta("figure_originale", look_id)
	tissues = SecondaryMotion.attach(skeleton, model, look_id, SecondaryMotion.tier_allows())
	skinned = SkinLook.apply(model, look_id) > 0
	tree = _build_tree()
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	# Frère de l'AnimationPlayer : mêmes chemins de pistes (racine = le modèle).
	player.get_parent().add_child(tree)
	tree.anim_player = tree.get_path_to(player)
	feet = FootAligner.attach(skeleton, loco.data.get("pieds", {}))
	life = IdleLife.attach(skeleton, player, look_id, {"clips": {}, "repos_vivant": true})
	if life != null:
		life.external = 0.0
	clip_count = ExplorationClips.attach(player, skeleton, model_path)
	animate(0.0, 0.0, 0.0)


func _process(_delta: float) -> void:
	if battle_guard and life != null:
		life.external = 0.0
	if _original_active and life != null:
		life.external = 0.0 if battle_guard or bool(tree.get("parameters/combat/active")) else 1.0
	if skinned:
		SkinLook.sync_fog(get_viewport())


## Met à jour les poids, la phase des pas et l'inclinaison dans les virages.
## [param speed] : vitesse au sol (m/s) ; [param turn_rate] : vitesse de virage (rad/s).
func animate(speed: float, turn_rate: float, delta: float) -> void:
	phase = loco.advance_phase(phase, speed, delta)
	var weights := loco.weights(speed)
	var moving: float = 1.0 - weights.idle
	tree.set("parameters/move/blend_amount", moving)
	if feet != null:
		feet.influence = moving * (1.0 - clip_weight)
	tree.set("parameters/run/blend_amount", loco.run_amount(speed))
	if life != null:
		var busy := battle_guard or bool(tree.get("parameters/combat/active"))
		life.external = 0.0 if busy else weights.idle * (1.0 - clip_weight) * (1.0 - swim_weight)
	tree.set("parameters/seek_walk/seek_request", loco.clip_time("walk", phase))
	tree.set("parameters/seek_run/seek_request", loco.clip_time("run", phase))
	var lean_data: Dictionary = loco.data.get("lean", {})
	var max_lean := deg_to_rad(float(lean_data.get("max_deg", 0.0)))
	var goal := clampf(turn_rate * speed * float(lean_data.get("per_turn_speed", 0.0)),
		-max_lean, max_lean)
	lean = lerpf(lean, goal, clampf(float(lean_data.get("follow", 8.0)) * delta, 0.0, 1.0))
	_pivot.rotation.z = lean
	_weigh(speed, delta)


## Penche le corps vers l'avant quand il prend de la vitesse, vers l'arrière quand il freine
## (l'arrêt se reçoit sur un pas, le demi-tour se lit), selon `poids` dans les données.
func _weigh(speed: float, delta: float) -> void:
	if delta <= 0.0:
		return
	var weight: Dictionary = loco.data.get("poids", {})
	var accel := (speed - _last_speed) / delta
	_last_speed = speed
	var max_pitch := deg_to_rad(float(weight.get("max_deg", 0.0)))
	# Avant = vers −z : rotation négative autour de x.
	var goal := clampf(-accel * deg_to_rad(float(weight.get("par_acceleration_deg", 0.0))),
		-max_pitch, max_pitch)
	pitch = lerpf(pitch, goal, clampf(float(weight.get("suivi", 12.0)) * delta, 0.0, 1.0))
	_pivot.rotation.x = pitch


## Vrai si le clip d'exploration [param clip] (« saut »…) est là pour ce corps.
func has_clip(clip: String) -> bool:
	return clip_count > 0 and player.has_animation(ExplorationClips.full_name(clip))


## Durée (s) du clip d'exploration [param clip], 0 s'il manque.
func clip_length(clip: String) -> float:
	return player.get_animation(ExplorationClips.full_name(clip)).length if has_clip(clip) else 0.0


## Rythme du clip [param clip] à l'instant [param time] : {ahead, rise} (part de l'avance et
## de la montée faites, quand le clip les donne ; voir [ExplorationClips]).
func clip_pace(clip: String, time: float) -> Dictionary:
	var out := {}
	if not has_clip(clip):
		return out
	var anim := player.get_animation(ExplorationClips.full_name(clip))
	for pair: Array in [["ahead", "avance_part"], ["rise", "montee_part"]]:
		if anim.has_meta(pair[1]) and not (anim.get_meta(pair[1]) as PackedFloat32Array).is_empty():
			out[pair[0]] = ExplorationClips.curve_at(anim, pair[1], time)
	return out


## Joue le clip d'exploration [param clip] à l'instant [param time] (s), mêlé au déplacement
## avec le poids [param weight] (0 : déplacement seul). Rend faux si le clip manque.
func pose_clip(clip: String, time: float, weight: float) -> bool:
	if not has_clip(clip):
		clip_weight = 0.0
		tree.set("parameters/gest/blend_amount", 0.0)
		return false
	var node := (tree.tree_root as AnimationNodeBlendTree).get_node("gest_clip") as AnimationNodeAnimation
	var full := ExplorationClips.full_name(clip)
	if node.animation != full:
		node.animation = full
	clip_playing = clip if weight > 0.0 else ""
	clip_weight = clampf(weight, 0.0, 1.0)
	tree.set("parameters/seek_gest/seek_request", maxf(0.0, time))
	tree.set("parameters/gest/blend_amount", clip_weight)
	if feet != null and clip_weight > 0.0:
		feet.influence = minf(feet.influence, 1.0 - clip_weight)
	return true


## Nage ([PlayerSwim]) : [param weight] 0 → 1 (0 : hors de l'eau), [param stroke] 0 (sur place)
## → 1 (brasse), clips joués au rythme [param rate]. Sans clips : rien (la course reste).
func swim(weight: float, stroke: float, rate: float, delta: float) -> void:
	var swim_clip := str(SwimRules.load_shared().data.get("clip_nage", "nage"))
	var tread_clip := str(SwimRules.load_shared().data.get("clip_sur_place", "sur_place_eau"))
	if not (has_clip(swim_clip) and has_clip(tread_clip)):
		return
	var root := tree.tree_root as AnimationNodeBlendTree
	(root.get_node("swim_clip") as AnimationNodeAnimation).animation = ExplorationClips.full_name(swim_clip)
	(root.get_node("tread_clip") as AnimationNodeAnimation).animation = ExplorationClips.full_name(tread_clip)
	_swim_time = fmod(_swim_time + delta * rate, clip_length(swim_clip))
	_tread_time = fmod(_tread_time + delta, clip_length(tread_clip))
	swim_weight = move_toward(swim_weight, clampf(weight, 0.0, 1.0), delta / 0.2) if delta > 0.0 \
		else clampf(weight, 0.0, 1.0)
	_stroke = move_toward(_stroke, clampf(stroke, 0.0, 1.0), delta / 0.3) if delta > 0.0 else stroke
	tree.set("parameters/seek_swim/seek_request", _swim_time)
	tree.set("parameters/seek_tread/seek_request", _tread_time)
	tree.set("parameters/swim_mix/blend_amount", _stroke)
	tree.set("parameters/water/blend_amount", swim_weight)
	position.y = -SwimRules.load_shared().sink(_stroke) * swim_weight
	if feet != null and swim_weight > 0.0:
		feet.influence = minf(feet.influence, 1.0 - swim_weight)


## Abaisse le corps de [param amount] mètres (se glisser sous une branche) : il se penche en
## arrière et descend un peu. Mouvement de remplacement tant que le clip Mixamo manque.
func crouch(amount: float) -> void:
	_pivot.position.y = -amount * 0.35
	_pivot.rotation.x = pitch + amount * 1.1


## Corps en vol plané ([param amount] de 0 à 1) : porté par le souffle d'Alma (un voile de vent
## clair l'entoure) ; [param lean] : penché en avant (pose de remplacement, sans clip).
func glide(amount: float, lean: bool = true) -> void:
	if amount > 0.0 and _wind == null:
		_wind = _make_wind()
		add_child(_wind)
	if _wind != null:
		_wind.emitting = amount > 0.3
	if not lean or (amount <= 0.0 and _pivot.rotation.x == pitch):
		return
	_pivot.rotation.x = pitch - amount * 0.6


## Voile de vent : 24 traits clairs qui filent autour du corps (particules CPU, sans ombre).
func _make_wind() -> CPUParticles3D:
	var wind := CPUParticles3D.new()
	wind.name = "SouffleAlma"
	wind.amount = 24
	wind.lifetime = 0.6
	wind.emitting = false
	wind.position = Vector3(0, 0.75, 0)
	wind.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	wind.emission_sphere_radius = 0.6
	wind.direction = Vector3(0, 0.2, 1)  # vers l'arrière du corps (il regarde vers −z)
	wind.spread = 12.0
	wind.gravity = Vector3.ZERO
	wind.initial_velocity_min = 2.5
	wind.initial_velocity_max = 4.0
	wind.local_coords = false
	var streak := QuadMesh.new()
	streak.size = Vector2(0.025, 0.35)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.albedo_color = Color(0.9, 0.97, 1.0, 0.45)
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.vertex_color_use_as_albedo = true
	streak.material = look
	wind.mesh = streak
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.0))
	fade.add_point(0.3, Color(1, 1, 1, 1.0))
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0.0))
	wind.color_ramp = fade
	wind.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return wind


## Joue une fois le geste de combat [param usage] (« frappe_lance »…) ; rend sa durée en
## secondes, ou 0 si la bibliothèque de combat ne l'a pas (le geste garde son seul élan).
func play_combat(usage: String, rate: float = 1.0) -> float:
	var clip := CombatMotionLibrary.prepare(usage, player, skeleton, {})
	if clip.is_empty():
		return 0.0
	if _original_active and not clip.begins_with(AuthoredCombatClips.LIBRARY + "/") \
			and life != null:
		life.external = 1.0
	_original_active = clip.begins_with(AuthoredCombatClips.LIBRARY + "/")
	# Le clip possède son anticipation et sa garde d'entrée : un fondu de deux poses
	# à deux mains ouvre la chaîne de prise, même si les deux poses seules sont justes.
	var shot := (tree.tree_root as AnimationNodeBlendTree).get_node("combat") as AnimationNodeOneShot
	var raccord: Dictionary = AuthoredCombatClips.data().raccord
	shot.fadein_time = float(raccord.entree_s) if _original_active else 0.08
	shot.fadeout_time = float(raccord.sortie_s) if _original_active else 0.18
	if _original_active and battle_guard:
		# La boucle masquée attend sur la pose commune pendant la frappe ; elle reprend
		# à vitesse normale après la récupération, au lieu de fondre deux prises déphasées.
		tree.set("parameters/guard_seek/seek_request", 0.0)
		tree.set("parameters/guard_rate/scale", 0.0)
	player.set_meta("mouvement_actif", clip.get_slice("/", 1))
	((tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip") as AnimationNodeAnimation).animation = clip
	rate = maxf(rate, 0.01)
	tree.set("parameters/combat_rate/scale", rate)
	tree.set("parameters/combat/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	return player.get_animation(clip).length / rate


## Position du pied de référence dans le repère du modèle (pour les tests et les outils).
func foot_position() -> Vector3:
	var bone := skeleton.find_bone(str(loco.data.get("foot_bone", "")))
	return skeleton.global_transform * skeleton.get_bone_global_pose(bone).origin


## Une base continue évite le retour au repos d'exploration entre approche, frappe et retrait.
func set_battle_guard(usage: String) -> void:
	var clip := BattleGuardPose.prepare(usage, player, skeleton)
	battle_guard = not clip.is_empty()
	tree.set("parameters/guard_rate/scale", 1.0)
	if battle_guard:
		((tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip") as AnimationNodeAnimation).animation = clip
		animate(0.0, 0.0, 0.0)
	tree.set("parameters/guard/blend_amount", 1.0 if battle_guard else 0.0)


## Une seule horloge pour l'attente et le retour, sans rejouer la respiration en OneShot accéléré.
func living_guard(usage: String) -> bool:
	var clip := BattleGuardPose.prepare(usage, player, skeleton)
	return not clip.is_empty() and bool(player.get_animation(clip).get_meta("garde_vivante", false))


func _build_tree() -> AnimationTree:
	# Repos, marche et course bouclent, comme dans CharacterModel : sans import réglé à la main
	# (Sika, les adultes), le repos s'arrêtait figé au bout d'un cycle.
	for clip: String in [loco.clips.idle, loco.clips.walk, loco.clips.run]:
		if player.has_animation(clip):
			player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	var root := AnimationNodeBlendTree.new()
	var nodes := {
		"idle": _clip(loco.clips.idle), "walk": _clip(loco.clips.walk),
		"run_clip": _clip(loco.clips.run), "seek_walk": AnimationNodeTimeSeek.new(),
		"seek_run": AnimationNodeTimeSeek.new(), "run": AnimationNodeBlend2.new(),
		"move": AnimationNodeBlend2.new(), "gest_clip": _clip(""),
		"seek_gest": AnimationNodeTimeSeek.new(), "gest": AnimationNodeBlend2.new(),
		"swim_clip": _clip(""), "seek_swim": AnimationNodeTimeSeek.new(),
		"tread_clip": _clip(""), "seek_tread": AnimationNodeTimeSeek.new(),
		"swim_mix": AnimationNodeBlend2.new(), "water": AnimationNodeBlend2.new(),
	}
	for key: String in nodes:
		root.add_node(key, nodes[key])
	root.connect_node("seek_walk", 0, "walk")
	root.connect_node("seek_run", 0, "run_clip")
	root.connect_node("run", 0, "seek_walk")
	root.connect_node("run", 1, "seek_run")
	root.connect_node("move", 0, "idle")
	root.connect_node("move", 1, "run")
	# Clip d'exploration (geste, arrêt, demi-tour) mêlé au déplacement ([ExplorationClips]).
	root.connect_node("seek_gest", 0, "gest_clip")
	root.connect_node("gest", 0, "move")
	root.connect_node("gest", 1, "seek_gest")
	# Nage : sur place ↔ nage selon l'élan, par-dessus le reste ([method swim]).
	root.connect_node("seek_swim", 0, "swim_clip")
	root.connect_node("seek_tread", 0, "tread_clip")
	root.connect_node("swim_mix", 0, "seek_tread")
	root.connect_node("swim_mix", 1, "seek_swim")
	root.connect_node("water", 0, "gest")
	root.connect_node("water", 1, "swim_mix")
	root.add_node("guard_clip", _clip(""))
	root.add_node("guard_seek", AnimationNodeTimeSeek.new())
	root.add_node("guard_rate", AnimationNodeTimeScale.new())
	root.connect_node("guard_seek", 0, "guard_clip")
	root.connect_node("guard_rate", 0, "guard_seek")
	root.add_node("guard", AnimationNodeBlend2.new())
	root.connect_node("guard", 0, "water")
	root.connect_node("guard", 1, "guard_rate")
	# Geste de combat joué une fois par-dessus (lot A2, [CombatClips]).
	root.add_node("combat_clip", _clip(""))
	root.add_node("combat_rate", AnimationNodeTimeScale.new())
	root.connect_node("combat_rate", 0, "combat_clip")
	var shot := AnimationNodeOneShot.new()
	shot.fadein_time = 0.08
	shot.fadeout_time = 0.18
	root.add_node("combat", shot)
	root.connect_node("combat", 0, "guard")
	root.connect_node("combat", 1, "combat_rate")
	root.connect_node("output", 0, "combat")
	var result := AnimationTree.new()
	result.name = "Animations"
	result.tree_root = root
	return result


func _clip(clip_name: String) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip_name
	return node


func combat_impact(usage: String) -> float:
	return CombatMotionLibrary.marker(usage, {}, player) \
		if CombatMotionLibrary.supports(usage, player, {}) else -1.0


func prepare_combat(usage: String) -> void:
	CombatMotionLibrary.prepare(usage, player, skeleton, {})


## La garde issue de Blender remplace le repos seulement sur le corps du combat concerné.
func combat_guard(clip: String = "") -> void:
	var idle := (tree.tree_root as AnimationNodeBlendTree).get_node("idle") as AnimationNodeAnimation
	idle.animation = clip if not clip.is_empty() else loco.clips.idle
	if not clip.is_empty() or battle_guard:
		set_battle_guard(clip if not clip.is_empty() else str(BattleMotions.data().appuis.retour_usage))
