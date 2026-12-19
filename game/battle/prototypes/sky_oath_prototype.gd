class_name SkyOathPrototype
extends Node3D
## Démonstration isolée, jamais appelée par BattleDirector ni inscrite au catalogue.
signal phase_changed(phase: String, at: float)
signal struck
var stage: BattleStage
var battle: Battle
var actor := "kame"
var victim := "garde_essomba#1"
var clock := 0.0
var phases: Array[String] = []
var contacts := 0
var hud: BattleHud
var _plate_visible := true
var _callback_mode := AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
var _pose_clock := 0.0
var _guard_clip := ""
var fx: SkyOathFx
var _spec: Dictionary
var _hero: Node3D
var _target: Node3D
var _model: KameModel
var _home: Transform3D
var _camera_home: Transform3D
var _near: Vector3
var _air: Vector3
var _lights: Dictionary = {}
var _environment: WorldEnvironment
var _original_environment: Environment
var _playing := false

func run(resolve: Callable = Callable()) -> bool:
	if stage == null or stage is BattleStage2D or battle == null:
		return false
	var fighter := battle.find(actor)
	if fighter == null or fighter.base_id != "kame" or fighter.weapon != "lance" \
			or not CharacterAge.is_adult("kame") or not fighter.is_up():
		return false
	_hero = stage.figure(actor)
	_target = stage.figure(victim)
	_model = AuthoredCombat3D.body(_hero)
	if _model == null or _target == null: return false
	var spear := _hero.find_child("Arme_lance",true,false) as MeshInstance3D
	if spear == null: return false
	_spec = SkyOathMotion.spec()
	_callback_mode=_model.tree.callback_mode_process
	_guard_clip=((_model.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip") as AnimationNodeAnimation).animation
	_home = _hero.transform
	_camera_home = stage.camera.transform
	var direction := (_target.position-_home.origin).normalized()
	_near = _target.position-direction*float(_spec.corps.portee_m)
	_air = _near-direction*float(_spec.corps.recul_aerien_m)+Vector3.UP*float(_spec.corps.ascension_m)
	var usage := BattleMotions.usage("percee","lance","estoc")
	BattleEquipment.update(_hero,usage)
	_model.set_battle_guard(_guard_clip if not _guard_clip.is_empty() else usage+":retour")
	_model.tree.advance(0)
	SkyOathMotion.prepare(_model)
	BattleFootwork.of(_hero).begin(Vector3.ZERO,1.7,true)
	fx = SkyOathFx.new()
	fx.stage=stage
	fx.spear=spear
	fx.eye=stage.camera
	fx.destination=_target.position
	fx.reduced=stage.reduced_motion
	fx.detail=bool(stage.fx.load.get("detail",false))
	fx.lights=bool(stage.fx.load.get("lumieres",false))
	add_child(fx)
	fx.build()
	fx.storm.rate=stage.speed
	fx.update(0,_home.origin)
	_save_lighting()
	_playing=true
	if is_instance_valid(hud): _plate_visible=hud._plate_layer.visible
	# Le clip et les nouveaux matériaux sont prêts avant de commencer l’horloge.
	await get_tree().process_frame
	if not is_instance_valid(self): return false
	await get_tree().process_frame
	if not is_instance_valid(self): return false
	_model.tree.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	SkyOathMotion.play(_model,1.0)
	_model.tree.advance(0)
	_pose_clock=0.0
	clock=0
	while clock<float(_spec.duree_s):
		apply(clock,resolve)
		await get_tree().process_frame
		if not is_instance_valid(self): return false
		clock=minf(float(_spec.duree_s),clock+get_process_delta_time()*stage.speed)
	apply(float(_spec.duree_s),resolve)
	_model.tree.set("parameters/combat/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	_model.tree.advance(0)
	BattleFootwork.of(_hero).release(stage.speed)
	await BattleFootwork.of(_hero).wait_idle()
	_restore()
	_playing=false
	fx.queue_free()
	return true

func apply(t: float, resolve: Callable = Callable()) -> void:
	# Une seule horloge pour le vrai squelette, la racine, la caméra et les effets.
	# Le mode film ne peut plus avaler toute l’animation lors d’une longue image de préparation.
	_model.tree.advance(maxf(0.0,t-_pose_clock))
	_pose_clock=t
	_model.skeleton.force_update_all_bone_transforms()
	var timeline: Dictionary = _spec.phases
	var ordered: Array = timeline.keys()
	ordered.sort_custom(func(a: String,b: String) -> bool: return float(timeline[a])<float(timeline[b]))
	for key: String in ordered:
		if t>=float(timeline[key]) and not key in phases:
			phases.append(key)
			_enter(key,resolve)
	var travel := trajectory(t,_home.origin,_near,_air,_spec)
	_hero.position=travel.position
	var feet:=BattleFootwork.of(_hero)
	if t>=float(timeline.approche) and t<float(timeline.resistance): feet.progress=float(travel.progress)
	if t>=float(timeline.retour): feet.progress=float(travel.progress)
	fx.update(t,_home.origin)
	if not stage.reduced_motion: _camera(t)
	var dim:=1.0-(1.0-float(_spec.lumiere_ambiante))*smoothstep(1.8,3.8,t)*(1.0-smoothstep(6.3,8.5,t))
	for light: DirectionalLight3D in _lights:
		if is_instance_valid(light): light.light_energy=float(_lights[light])*dim
	if _environment!=null: _environment.environment.ambient_light_energy=_original_environment.ambient_light_energy*dim

func _enter(key: String,resolve: Callable) -> void:
	var feet:=BattleFootwork.of(_hero)
	match key:
		"approche": feet.begin_burst(_near-_home.origin,1.7)
		"resistance":
			feet.release(stage.speed)
			stage.play_hit(victim,false,actor)
		"elevation":
			BattleFootwork.stop(_hero)
			if is_instance_valid(hud): hud._plate_layer.visible=false
		"impact":
			_hero.position=_near
			feet.begin(Vector3.ZERO,1.7,true)
			contacts+=1
			if resolve.is_valid(): resolve.call()
			stage.play_hit(victim,true,actor)
			stage.shake(.065 if not stage.reduced_motion else 0)
			struck.emit()
		"retour": feet.begin_burst(_home.origin-_near,1.7)
	phase_changed.emit(key,clock)

static func trajectory(t: float,home: Vector3,near_: Vector3,air: Vector3,spec: Dictionary) -> Dictionary:
	var p: Dictionary=spec.phases
	var at:=home
	var progress:=0.0
	if t<float(p.approche):
		at.y-=sin(PI*t/float(p.approche))*float(spec.corps.charge_flexion_m)
	elif t<float(p.resistance):
		progress=clampf((t-float(p.approche))/(float(p.resistance)-float(p.approche)),0,1)
		var k:=BattleBurstTravel.phases(progress)
		at=home.lerp(near_,float(k.avance))+Vector3.UP*float(k.hauteur)
	elif t<float(p.elevation): at=near_
	elif t<float(p.couronne): at=near_.lerp(air,smoothstep(float(p.elevation),float(p.couronne),t))
	elif t<float(p.plongeon): at=air
	elif t<float(p.impact): at=air.lerp(near_,pow(clampf((t-float(p.plongeon))/(float(p.impact)-float(p.plongeon)),0,1),2))
	elif t<float(p.retour):
		at=near_
		var down:=smoothstep(float(p.impact),float(p.reception),t)*(1.0-smoothstep(float(p.reception),float(p.retour),t))
		at.y-=float(spec.corps.reception_flexion_m)*down
	else:
		progress=clampf((t-float(p.retour))/(float(spec.duree_s)-float(p.retour)),0,1)
		var k:=BattleBurstTravel.phases(progress)
		at=near_.lerp(home,float(k.avance))+Vector3.UP*float(k.hauteur)
	return {"position":at,"progress":progress}

func _camera(t: float) -> void:
	var target:=_target.position
	var focus:=(_home.origin+target)*.5
	var dir:=Vector3(_camera_home.origin.x-focus.x,0,_camera_home.origin.z-focus.z).normalized()
	var wide_focus:=focus+Vector3.UP*float(_spec.camera.regard_y)
	var wide:=Transform3D(Basis(),focus+dir*float(_spec.camera.large_recul_m)+Vector3.UP*float(_spec.camera.large_hauteur_m)).looking_at(wide_focus)
	var close_focus:=(_near+target)*.5+Vector3.UP*.95
	var close:=Transform3D(Basis(),close_focus+dir*float(_spec.camera.proche_recul_m)+Vector3.UP*float(_spec.camera.proche_hauteur_m)).looking_at(close_focus)
	var frame:=_camera_home.interpolate_with(close,smoothstep(0,1.8,t))
	frame=frame.interpolate_with(wide,smoothstep(2.35,3.5,t))
	var impact_focus:=(_near+target)*.5+Vector3.UP*float(_spec.camera.impact_regard_y)
	var impact_frame:=Transform3D(Basis(),impact_focus+dir*float(_spec.camera.impact_recul_m)+Vector3.UP*float(_spec.camera.impact_hauteur_m)).looking_at(impact_focus)
	frame=frame.interpolate_with(impact_frame,smoothstep(float(_spec.phases.plongeon),float(_spec.phases.impact),t))
	frame=frame.interpolate_with(_camera_home,smoothstep(6.5,8.5,t))
	stage.camera.transform=stage.clear_of_walls(frame,wide_focus if t>2.8 and t<float(_spec.phases.plongeon) else impact_focus)

func _save_lighting() -> void:
	for light: DirectionalLight3D in stage.get_parent().find_children("*","DirectionalLight3D",true,false):
		_lights[light]=light.light_energy
	var envs:=stage.get_parent().find_children("*","WorldEnvironment",true,false)
	if not envs.is_empty():
		_environment=envs[0]
		_original_environment=_environment.environment
		_environment.environment=_original_environment.duplicate()

func _restore() -> void:
	if is_instance_valid(_hero):
		_hero.transform=_home
		BattleFootwork.stop(_hero)
	if is_instance_valid(_model):
		_model.tree.set("parameters/combat/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
		_model.tree.advance(0)
		_model.set_battle_guard(_guard_clip)
		_model.tree.advance(0)
		_model.tree.callback_mode_process=_callback_mode
	if is_instance_valid(hud): hud._plate_layer.visible=_plate_visible
	if is_instance_valid(stage) and stage.camera!=null: stage.camera.transform=_camera_home
	for light: DirectionalLight3D in _lights:
		if is_instance_valid(light): light.light_energy=float(_lights[light])
	if is_instance_valid(_environment): _environment.environment=_original_environment
	_lights.clear()
	_environment=null

func _exit_tree() -> void:
	if _playing: _restore()
