class_name PerformancePose
extends SkeletonModifier3D
## Poses de jeu par-dessus le repos, dans le repère du corps. Les pieds gardent leur hauteur :
## la flexion des jambes abaisse le bassin, plutôt que d'enfoncer le personnage dans le sol.

var frame: Node3D
var _face: FaceLife
var angles: Dictionary = {}
var breath: float = 0.0
var clock: float = 0.0
## Écart osseux historique, ou pénétration résiduelle en mode `_appuis_surface`.
var last_foot_error: float = 0.0
var _cloth_etonde: RefCounted
var _cloth_ngono: RefCounted
var _cloth: RefCounted
var ground_surface:Node3D
var _surface_feet: RefCounted
var last_surface_feet: Dictionary = {}
var _surface_body: RefCounted
var last_surface_body: Dictionary = {}
var last_hip_drop: float = 0.0
## Hauteur de chaque appui d'un corps couché au-dessus du sol, après correction (mesure de test).
var last_lying: Dictionary = {}
var last_face: Vector3 = Vector3.INF
var clip_hands:Dictionary={}
var last_head:=Transform3D.IDENTITY
var last_head_valid:=false
var last_hands: Dictionary = {}
var last_palm_frames: Dictionary = {}
var last_fingers: Dictionary = {}
## Les poses modifiées sont temporaires dans Godot : exporter leurs points réels pour les partenaires.
var last_points: Dictionary = {}
var contacts: Dictionary = {}
var open_palms: Array[String] = []
var contact_weight: float = 0.0
var focus: Dictionary = {}
var focus_point: Vector3 = Vector3.INF
var last_contact_error: Dictionary = {}
var last_gaze_error: float = INF
## Pour une démonstration sans saut : semelle sous le talon ou les orteils, selon leur inclinaison.
var grounded: bool = false
var ground_contacts: Array[Dictionary] = []
var last_ground_points: Array[Vector3] = []
var _carry_idle:Dictionary={}
var carry_targets:Dictionary={}
var palm_overrides:Dictionary={}


static func attach(model: CharacterModel) -> PerformancePose:
	if model == null or model.skeleton == null:
		return null
	return attach_skeleton(model.skeleton, model)


## Le héros conserve son vrai corps et son arbre de locomotion pendant une prise.
static func attach_skeleton(skeleton: Skeleton3D, body: Node3D) -> PerformancePose:
	if skeleton == null or body == null: return null
	var dialogue := skeleton.get_node_or_null("PostureDialogue") as DialoguePose
	if dialogue != null: dialogue.release()
	var pose := PerformancePose.new()
	pose.name = "JeuCorps"
	pose.frame = body
	pose._face = FaceLife.of(body)
	skeleton.add_child(pose)
	return pose


## Appuis d'un corps couché (`_sol`).
const LYING: Array[String] = ["Hips", "Spine2", "Head", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]


func _process_modification_with_delta(delta: float) -> void:
	var skel := get_skeleton()
	if skel == null or not is_instance_valid(frame):
		return
	if angles.has("_robe_tamo") or _cloth!=null:
		if _cloth==null:_cloth=preload("res://game/characters/performance_cloth.gd").new(frame,self)
		_cloth.apply(angles.get("_robe_tamo",[0,0,0]))
	if angles.has("_robe_etonde") or _cloth_etonde!=null:
		if _cloth_etonde==null:_cloth_etonde=preload("res://game/characters/performance_cloth.gd").new(frame,self,"res://data/personnages/tissu_serment_etonde.json")
		_cloth_etonde.apply(angles.get("_robe_etonde",[0,0,0]))
	if angles.has("_chale_ngono") or _cloth_ngono!=null:
		if _cloth_ngono==null:_cloth_ngono=preload("res://game/characters/performance_cloth.gd").new(frame,self,"res://data/personnages/tissu_chale_ngono.json")
		_cloth_ngono.apply(angles.get("_chale_ngono",[0,0,0]))
	clock += delta
	var hips := DialoguePose.bone_of(skel, "Hips")
	var feet := [DialoguePose.bone_of(skel, "LeftFoot"), DialoguePose.bone_of(skel, "RightFoot")]
	if hips < 0 or feet[0] < 0 or feet[1] < 0:
		return
	var height := _feet_y(skel, feet)
	if grounded:
		if ground_contacts.is_empty():
			for name_: String in ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"]:
				var bone := DialoguePose.bone_of(skel, name_)
				if bone < 0: continue
				var rest := skel.global_transform * skel.get_bone_global_rest(bone)
				var sole := rest.origin
				sole.y = frame.global_position.y
				ground_contacts.append({"os":bone, "point":rest.affine_inverse() * sole})
		height = frame.global_position.y
	var to_skel := skel.global_basis.orthonormalized().inverse() * frame.global_basis.orthonormalized()
	# Une main chargée garde son portage ; les jambes et le buste conservent la marche.
	for side:String in ["Left","Right"]:
		if float(angles.get("_portage_"+side,[0,0,0])[0])<=0.:continue
		for part:String in ["Shoulder","Arm","ForeArm","Hand"]:
			var bone:=DialoguePose.bone_of(skel,side+part)
			if bone<0:continue
			if not _carry_idle.has(bone):_carry_idle[bone]=skel.get_bone_pose(bone)
			var held:Transform3D=_carry_idle[bone]
			skel.set_bone_pose_position(bone,held.origin)
			skel.set_bone_pose_rotation(bone,held.basis.get_rotation_quaternion())
			skel.set_bone_pose_scale(bone,held.basis.get_scale())
	# Prendre tous les repères avant les retouches : sinon une rotation du buste entraîne
	# deux fois celle des bras dans les chaînes hiérarchiques.
	var turns: Array = []
	for name_: String in angles:
		var bone := DialoguePose.bone_of(skel, name_)
		if bone < 0:
			continue
		var parent := skel.get_bone_parent(bone)
		var basis := skel.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis()
		var a := Vector3(angles[name_][0], angles[name_][1], angles[name_][2])
		if name_ == "Spine2":
			a.x += sin(clock * TAU / 2.8) * breath
		turns.append([bone, basis, a])
	for turn: Array in turns:
		skel.set_bone_pose_rotation(turn[0], DialoguePose.local_turn(
			skel.get_bone_pose_rotation(turn[0]), turn[1], to_skel, turn[2]))
	# `_poing_Right` / `_poing_Left` [degrés] : la main se ferme sur ce qu'elle tient, phalange par
	# phalange autour de l'axe propre du doigt (indépendant de l'orientation du bras).
	for side: String in ["Left", "Right"]:
		var fist: Array = angles.get("_poing_" + side, [])
		if fist.is_empty() or is_zero_approx(float(fist[0])): continue
		for finger: String in ["Index", "Middle", "Ring", "Pinky"]:
			for joint in 3:
				var bone := DialoguePose.bone_of(skel, side + "Hand" + finger + str(joint + 1))
				if bone >= 0:
					skel.set_bone_pose_rotation(bone, skel.get_bone_rest(bone).basis.get_rotation_quaternion() * Quaternion(Vector3.BACK, deg_to_rad(float(fist[0]))))
	var lift := _feet_y(skel, feet) - height
	# `_sol` [poids, épaisseur] : corps couché. Le point le plus bas du tronc, de la tête et des
	# membres se pose au sol, au lieu des seuls pieds : le buste ne flotte plus au-dessus de son ombre.
	var lying: Array = angles.get("_sol", [])
	if lying.size() >= 2 and float(lying[0]) > 0.0:
		var low := INF
		for name_: String in LYING:
			var bone := DialoguePose.bone_of(skel, name_)
			if bone >= 0:
				low = minf(low, (skel.global_transform * skel.get_bone_global_pose(bone)).origin.y)
		if low < INF:
			lift = lerpf(lift, low - (frame.global_position.y + float(lying[1])), clampf(float(lying[0]), 0.0, 1.0))
	last_hip_drop = lift
	var parent := skel.get_bone_parent(hips)
	var parent_basis := skel.global_basis * (skel.get_bone_global_pose(parent).basis if parent >= 0 else Basis())
	skel.set_bone_pose_position(hips, skel.get_bone_pose_position(hips) - parent_basis.inverse() * Vector3.UP * lift)
	last_surface_feet.clear()
	var surfaces: Array = angles.get("_appuis_surface", [])
	if not surfaces.is_empty() and float(surfaces[0]) > 0.0:
		if _surface_feet == null:
			_surface_feet = preload("res://game/characters/performance_foot_surface.gd").new(skel, frame,"pieds",ground_surface)
		last_surface_feet = _surface_feet.measure()
		var rise := float(last_surface_feet.lift)
		if rise > 0.0:
			skel.set_bone_pose_position(hips, skel.get_bone_pose_position(hips) + parent_basis.inverse() * Vector3.UP * rise)
			last_hip_drop -= rise
	last_surface_body.clear()
	var body_support: Array = angles.get("_appuis_corps", [])
	if not body_support.is_empty() and float(body_support[0]) > 0.0:
		if _surface_body == null:
			_surface_body = preload("res://game/characters/performance_foot_surface.gd").new(skel, frame, "corps")
		last_surface_body = _surface_body.measure()
		var rise := float(last_surface_body.lift)
		if rise > 0.0:
			skel.set_bone_pose_position(hips, skel.get_bone_pose_position(hips) + parent_basis.inverse() * Vector3.UP * rise)
			last_hip_drop -= rise
	last_foot_error = absf(_feet_y(skel, feet) - height)
	if not last_surface_feet.is_empty():
		last_foot_error = maxf(0.0, -float(last_surface_feet.minimum) - float(last_surface_feet.lift))
	last_lying.clear()
	if lying.size() >= 2 and float(lying[0]) > 0.0:
		for name_: String in LYING:
			var bone := DialoguePose.bone_of(skel, name_)
			if bone >= 0:
				last_lying[name_] = (skel.global_transform * skel.get_bone_global_pose(bone)).origin.y - frame.global_position.y
	for side: String in open_palms: PerformanceReach.offer(skel, frame, side)
	var contact_factors:Dictionary={}
	for side: String in contacts:
		var factor:float=clampf(float(angles.get("_contact_"+side,[1.,0,0])[0]),0.,1.)
		contact_factors[side]=factor
		var strength:=contact_weight*factor
		if strength<=0.:
			last_contact_error.erase(side)
			continue
		var target := _target(contacts[side])+_hand_shift(side)
		if target != Vector3.INF:
			if bool(contacts[side].get("paume_sol", false)) or bool(contacts[side].get("paume_surface", false)):
				last_contact_error[side] = PerformanceReach.touch_surface(skel, frame, side, target, strength,
					bool(contacts[side].get("doigts_etendus", false)), contacts[side].get("normale", Vector3.UP), _contact_vector(side,"direction_doigts"),_contact_vector(side,"pole_coude"),float(angles.get("_doigts_etendus_"+side,[1.,0,0])[0]))
			elif bool(contacts[side].get("paume", false)):
				last_contact_error[side] = PerformanceReach.hold_hand(skel, frame, side, contacts[side].skeleton, str(contacts[side].os), strength, bool(contacts[side].get("doigts_paralleles",false)), bool(contacts[side].get("coude_serre",false)), _hand_shift(side),_contact_vector(side,"pole_coude"))
			else:
				last_contact_error[side] = PerformanceReach.arm(skel, frame, side, target, strength, bool(contacts[side].get("coude_serre", false)),_contact_vector(side,"pole_coude"))
	var finger_targets: Dictionary={}
	for side:String in carry_targets:
		var strength:=float(angles.get("_portage_"+side,[0,0,0])[0])
		if strength<=0.:continue
		var point:Array=carry_targets[side]
		var offset:Array=angles.get("_offset_portage_"+side,[0,0,0])
		var local:=Vector3(point[0]+offset[0],point[1]+offset[1],point[2]+offset[2])
		var target:=frame.global_position+frame.global_basis.orthonormalized()*local
		PerformanceReach.arm(skel,frame,side,target,strength)
	for side: String in contacts:
		for finger: String in contacts[side].get("doigts",{}):
			finger_targets[side+"_"+finger]=_target(contacts[side].doigts[finger])+_hand_shift(side)
	last_fingers = preload("res://game/characters/performance_fingers.gd").apply(skel, angles, finger_targets, contact_weight,contact_factors)
	var wanted := _target(focus)
	if wanted != Vector3.INF:
		focus_point = wanted if focus_point == Vector3.INF else focus_point.lerp(wanted, 1.0 - exp(-5.0 * delta))
		last_gaze_error = PerformanceReach.look(skel, frame, focus_point, float(focus.get("rotation_max_deg",38.0)))
		if is_instance_valid(_face): _face.look(focus_point)
	preload("res://game/characters/performance_clip_hands.gd").apply(self,skel,frame)
	var head := DialoguePose.bone_of(skel, "Head")
	if head >= 0:
		last_head=skel.global_transform*skel.get_bone_global_pose(head)
		last_head_valid=true
		last_face = last_head.origin + Vector3.UP * 0.08
	for bone_name: String in ["Spine2", "Head", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand", "LeftHandIndex1", "RightHandIndex1", "LeftHandThumb1", "RightHandThumb1", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "Hips"]:
		var bone := DialoguePose.bone_of(skel, bone_name)
		if bone >= 0: last_points[bone_name] = PerformanceReach.point(skel, bone)
	for side: String in ["Left", "Right"]:
		if last_points.has(side + "Hand"):
			last_hands[side] = frame.to_local(last_points[side + "Hand"])
			last_palm_frames[side] = skel.global_transform * skel.get_bone_global_pose(DialoguePose.bone_of(skel, side+"Hand"))


func _hand_shift(side: String) -> Vector3:
	var raw: Array=angles.get("_offset_contact_"+side,[])
	return Vector3(raw[0],raw[1],raw[2]) if raw.size()==3 else Vector3.ZERO


func _feet_y(skel: Skeleton3D, feet: Array) -> float:
	if grounded and not ground_contacts.is_empty():
		last_ground_points.clear()
		var lowest := INF
		for contact: Dictionary in ground_contacts:
			var point: Vector3 = skel.global_transform * skel.get_bone_global_pose(contact.os) * contact.point
			last_ground_points.append(point)
			lowest = minf(lowest, point.y)
		return lowest
	var left := skel.global_transform * skel.get_bone_global_pose(feet[0]).origin
	var right := skel.global_transform * skel.get_bone_global_pose(feet[1]).origin
	return minf(left.y, right.y)


func _target(binding: Dictionary) -> Vector3:
	if binding.get("point") is Vector3: return binding.point
	if is_instance_valid(binding.get("node")):
		var marker:=binding.node as Node3D
		return (marker.get_meta("contact_fixe_monde",marker.global_position) as Vector3)+(binding.get("decalage",Vector3.ZERO) as Vector3)
	var skel := binding.get("skeleton") as Skeleton3D
	if not is_instance_valid(skel):
		return Vector3.INF
	var bone := DialoguePose.bone_of(skel, str(binding.get("os", "Head")))
	if bone < 0:
		return Vector3.INF
	var performed := skel.get_node_or_null("JeuCorps") as PerformancePose
	if str(binding.get("repere", "")) == "tete":
		var rest := skel.get_bone_global_rest(bone).basis
		var played:=performed.last_head if performed!=null and performed.last_head_valid else skel.global_transform*skel.get_bone_global_pose(bone)
		return played*(rest.inverse()*(binding.get("decalage",Vector3.ZERO) as Vector3))
	if str(binding.get("os", "Head")) == "Head" and performed != null and performed.last_face != Vector3.INF:
		return performed.last_face + (binding.get("decalage", Vector3.ZERO) as Vector3)
	var point: Vector3 = performed.last_points.get(str(binding.get("os", "Head")), Vector3.INF) if performed != null else Vector3.INF
	if point == Vector3.INF: point = PerformanceReach.point(skel, bone)
	# Un point pris le long du membre (le milieu de l'avant-bras) plutôt qu'à son articulation.
	var toward := str(binding.get("vers", ""))
	if toward != "" and performed != null and performed.last_points.has(toward):
		point = point.lerp(performed.last_points[toward], float(binding.get("part", .5)))
	return point + (binding.get("decalage", Vector3.ZERO) as Vector3)


func _exit_tree() -> void:
	if _cloth!=null:_cloth.release()
	if _cloth_etonde!=null:_cloth_etonde.release()
	if _cloth_ngono!=null:_cloth_ngono.release()


func _contact_vector(side:String,key:String) -> Vector3:
	var values:Array=angles.get("_"+key+"_"+side,[])
	return Vector3(values[0],values[1],values[2]) if values.size()==3 else contacts[side].get(key,Vector3.INF)
