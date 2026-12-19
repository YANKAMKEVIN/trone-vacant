class_name AdultSpearClips3D
extends RefCounted
## Boucle adulte à deux mains : source existante conservée, IK cuite et souffle sans dérive des pieds.
const PATH := "res://data/battle/duel_adulte_3d.json"
const LIBRARY := "duel_adulte"

static func data() -> Dictionary:
	return DataFile.load_dict(PATH)

static func vector(a: Array) -> Vector3:
	return Vector3(float(a[0]),float(a[1]),float(a[2]))

static func prepare(model: KameModel,kind: String="garde",profile: Dictionary={}) -> String:
	var name:=LIBRARY+"/"+kind
	if model.player.has_animation(name): return name
	var settings:=data()
	var weight:=float(settings.get("posture",{}).get("repos_poids",0))
	var spec: Dictionary=settings[kind] if profile.is_empty() else profile
	var source_name:=BattleGuardPose.prepare(str(settings.source_usage),model.player,model.skeleton)
	var source:=model.player.get_animation(source_name)
	var neutral:=_neutral(model)
	var hand_offset:=_hand_offset(source,neutral)
	var out:=source.duplicate(true) as Animation
	out.length=float(spec.duree_s)
	out.loop_mode=Animation.LOOP_LINEAR if kind=="garde" or bool(spec.get("boucle",false)) else Animation.LOOP_NONE
	out.set_meta("garde_vivante",out.loop_mode==Animation.LOOP_LINEAR)
	for track in out.get_track_count():
		out.track_set_interpolation_type(track,Animation.INTERPOLATION_LINEAR)
		while out.track_get_key_count(track)>0: out.track_remove_key(track,0)
	var tracks:=CombatArmPose._tracks(out)
	var scale_:=CombatClips.hips_height(model.skeleton)/.95
	for frame in int(ceil(out.length*float(settings.hz)))+1:
		var t:=minf(out.length,float(frame)/float(settings.hz))
		var pose:=pose_at(spec,t)
		for track in out.get_track_count():
			if source.track_get_key_count(track)==0: continue
			var value: Variant=source.track_get_key_value(track,0)
			var bone:=str(out.track_get_path(track).get_concatenated_subnames())
			var key:=str(out.track_get_type(track))+"/"+bone
			if neutral.has(key):
				if value is Quaternion: value=(value as Quaternion).slerp(neutral[key],weight)
				elif value is Vector3: value=(value as Vector3).lerp(neutral[key],weight)
			if out.track_get_type(track)==Animation.TYPE_ROTATION_3D:
				var angles:=Vector3.ZERO
				if bone.ends_with("Spine1"): angles=pose.torse*.3
				if bone.ends_with("Spine2"): angles=pose.torse
				value=(value as Quaternion)*Quaternion.from_euler(angles*PI/180)
			elif out.track_get_type(track)==Animation.TYPE_POSITION_3D and bone.ends_with("Hips"):
				value=(value as Vector3)+(pose.bassin as Vector3)*scale_
			out.track_insert_key(track,t,value)
		var target: Vector3=(pose.main as Vector3)*scale_+hand_offset
		var axis: Vector3=pose.axe
		CombatArmPose._solve(out,model.skeleton,tracks,"Right",target,{"axe":axis},t,1)
		var fk:=CombatArmPose.poses(out,model.skeleton,tracks,t)
		var right:=DialoguePose.bone_of(model.skeleton,"RightHand")
		target=fk[right].origin+axis*float(spec.get("ecart_mains",settings.ecart_mains))*scale_
		if bool(spec.get("une_main",false)):
			target=_free_hand(spec,t)*scale_+hand_offset
			axis=Vector3(.1,-.8,.4).normalized()
		CombatArmPose._solve(out,model.skeleton,tracks,"Left",target,{"axe":axis},t,1)
	if not model.player.has_animation_library(LIBRARY): model.player.add_animation_library(LIBRARY,AnimationLibrary.new())
	model.player.get_animation_library(LIBRARY).add_animation(kind,out)
	model.tree.clear_caches()
	return name

## Le premier échantillon de parade était une fente d'effort, pas une garde durable.
## Mélanger le repos du même modèle garde son échelle et ses rotations locales.
static func _neutral(model: KameModel) -> Dictionary:
	var spec: Dictionary=data().get("posture",{})
	var name:=String(spec.get("repos_clip",""))
	var out: Dictionary={}
	if name.is_empty() or not model.player.has_animation(name): return out
	var clip:=model.player.get_animation(name)
	for i in clip.get_track_count():
		if clip.track_get_key_count(i)==0: continue
		var kind:=clip.track_get_type(i)
		if not kind in [Animation.TYPE_ROTATION_3D,Animation.TYPE_POSITION_3D]: continue
		var bone:=str(clip.track_get_path(i).get_concatenated_subnames())
		if "Hand" in bone: continue # redresser le corps ne doit pas ouvrir la prise de l'arme
		out[str(kind)+"/"+bone]=clip.track_get_key_value(i,0)
	return out

## Les prises suivent la remontée du bassin : les bras ne cherchent pas l'ancienne fente.
static func _hand_offset(source: Animation,neutral: Dictionary) -> Vector3:
	for i in source.get_track_count():
		if source.track_get_type(i)!=Animation.TYPE_POSITION_3D or source.track_get_key_count(i)==0: continue
		var bone:=str(source.track_get_path(i).get_concatenated_subnames())
		var key:=str(Animation.TYPE_POSITION_3D)+"/"+bone
		if bone.ends_with("Hips") and neutral.has(key):
			var from: Vector3=source.track_get_key_value(i,0)
			var to: Vector3=neutral[key]
			return Vector3.UP*(to.y-from.y)*float(data().posture.repos_poids)
	return Vector3.ZERO

static func pose_at(spec: Dictionary,t: float) -> Dictionary:
	if not spec.has("poses"):
		var breath:=sin(TAU*t/float(spec.duree_s))
		return {"main":vector(spec.main)+Vector3.UP*float(spec.main_souffle_m)*breath,
			"axe":vector(spec.axe).normalized(),"torse":Vector3(float(spec.souffle_deg)*breath,0,0),"bassin":Vector3.ZERO}
	var keys: Array=spec.poses
	for i in range(1,keys.size()):
		if t<=float(keys[i].t):
			var a: Dictionary=keys[i-1]
			var b: Dictionary=keys[i]
			var k:=smoothstep(float(a.t),float(b.t),t)
			return {"main":vector(a.main).lerp(vector(b.main),k),
				"axe":vector(a.axe).lerp(vector(b.axe),k).normalized(),
				"torse":vector(a.torse).lerp(vector(b.torse),k),"bassin":vector(a.bassin).lerp(vector(b.bassin),k)}
	var last: Dictionary=keys[-1]
	return {"main":vector(last.main),"axe":vector(last.axe).normalized(),"torse":vector(last.torse),"bassin":vector(last.bassin)}

## Bras libre des gardes à une main ; la lance garde sa contrainte de hampe inchangée.
static func _free_hand(spec: Dictionary,t: float) -> Vector3:
	var keys: Array=spec.poses
	for i in range(1,keys.size()):
		if t<=float(keys[i].t):
			return vector(keys[i-1].libre).lerp(vector(keys[i].libre),
				smoothstep(float(keys[i-1].t),float(keys[i].t),t))
	return vector(keys[-1].libre)
