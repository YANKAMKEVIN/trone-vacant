class_name GuardLivingDuel3D
extends RefCounted
## Le garde attend sur ses appuis, pas dans la fin d'une fente qui traverse son adversaire.
const PATH := "res://data/battle/garde_adversaire_3d.json"
const CLIP := "garde_adulte/attente"

static func body(figure: Node3D) -> CharacterModel:
	if figure == null: return null
	for child in figure.get_children():
		if child is CharacterModel: return child
	return null

static func active(figure: Node3D) -> bool:
	var model := body(figure)
	return model != null and model.combat_idle == CLIP

static func prepare(model: CharacterModel) -> String:
	if model.player.has_animation(CLIP): return CLIP
	var spec := DataFile.load_dict(PATH)
	var source_name := BattleGuardPose.prepare(str(spec.source_usage),model.player,model.skeleton)
	var source := model.player.get_animation(source_name)
	var rest := model.player.get_animation(str(model.entry.clips.idle))
	var neutral: Dictionary = {}
	for track in rest.get_track_count():
		if rest.track_get_key_count(track)==0: continue
		var bone := str(rest.track_get_path(track).get_concatenated_subnames())
		if "Hand" in bone: continue
		neutral[str(rest.track_get_type(track))+"/"+bone]=rest.track_get_key_value(track,0)
	var out := source.duplicate(true) as Animation
	out.length = float(spec.duree_s)
	out.loop_mode = Animation.LOOP_LINEAR
	out.set_meta("garde_vivante",true)
	for track in out.get_track_count():
		out.track_set_interpolation_type(track,Animation.INTERPOLATION_LINEAR)
		while out.track_get_key_count(track)>0: out.track_remove_key(track,0)
	var tracks := CombatArmPose._tracks(out)
	var scale_ := CombatClips.hips_height(model.skeleton)/.95
	var offset := Vector3.ZERO
	for frame in int(ceil(out.length*float(spec.hz)))+1:
		var t := minf(out.length,frame/float(spec.hz))
		var breath := sin(TAU*t/out.length)
		for track in out.get_track_count():
			if source.track_get_key_count(track)==0: continue
			var value: Variant = source.track_get_key_value(track,0)
			var bone := str(out.track_get_path(track).get_concatenated_subnames())
			var kind := out.track_get_type(track)
			var key := str(kind)+"/"+bone
			if neutral.has(key):
				if value is Quaternion: value=(value as Quaternion).slerp(neutral[key],float(spec.repos_poids))
				elif value is Vector3:
					var initial: Vector3=value
					value=(value as Vector3).lerp(neutral[key],float(spec.repos_poids))
					if bone.ends_with("Hips"): offset=Vector3.UP*((value as Vector3).y-initial.y)
			if kind==Animation.TYPE_ROTATION_3D and bone.ends_with("Spine2"):
				value=(value as Quaternion)*Quaternion(Vector3.RIGHT,deg_to_rad(float(spec.souffle_deg))*breath)
			out.track_insert_key(track,t,value)
		var hand := AdultSpearClips3D.vector(spec.main)*scale_+offset+Vector3.UP*float(spec.souffle_m)*breath
		var axis := AdultSpearClips3D.vector(spec.axe).normalized()
		CombatArmPose._solve(out,model.skeleton,tracks,"Right",hand,{"axe":axis},t,1)
		var fk := CombatArmPose.poses(out,model.skeleton,tracks,t)
		var right := DialoguePose.bone_of(model.skeleton,"RightHand")
		hand=fk[right].origin+axis*float(spec.ecart_mains)*scale_
		CombatArmPose._solve(out,model.skeleton,tracks,"Left",hand,{"axe":axis},t,1)
	if not model.player.has_animation_library("garde_adulte"):
		model.player.add_animation_library("garde_adulte",AnimationLibrary.new())
	model.player.get_animation_library("garde_adulte").add_animation("attente",out)
	model.player.clear_caches()
	return CLIP

static func finish(d: BattleDirector,uid: String) -> bool:
	var figure := d.stage.figure(uid)
	if not active(figure): return d.battle.find(uid).is_up()
	var model := body(figure)
	var clip := String(model.player.current_animation)
	while d.battle.find(uid).is_up() and model.player.current_animation==clip:
		if clip==CLIP or not model.player.has_animation(clip): break
		if model.player.get_animation(clip).loop_mode!=Animation.LOOP_NONE: break
		await d.stage.get_tree().process_frame
	return d.battle.find(uid).is_up()
