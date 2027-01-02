extends SkeletonModifier3D
## Hampe rigide guidée par les deux vraies paumes, après l'évaluation de leur pose.
## Les mains peuvent glisser sur la hampe ; ni le maillage ni les bras ne sont étirés.
var item: Node3D
var frame: Node3D
var radius := .018
var stable_wrists:bool=false
var wrist_bases:Dictionary={}
var contacts: Dictionary = {}
var grip_local := Vector3.ZERO

func _process_modification_with_delta(_delta: float) -> void:
	if is_queued_for_deletion() or not is_instance_valid(item) or not is_instance_valid(frame): return
	var skeleton := get_skeleton()
	if stable_wrists:
		var performed:=skeleton.get_node_or_null("JeuCorps") as PerformancePose
		if performed!=null and not performed.last_head_valid:return
		for side:String in ["Left","Right"]:
			var bone:=DialoguePose.bone_of(skeleton,side+"Hand")
			if bone<0:continue
			var pose:=skeleton.get_bone_global_pose(bone)
			if not wrist_bases.has(side):wrist_bases[side]=(frame.global_basis.inverse()*skeleton.global_basis*pose.basis).orthonormalized()
			var size:Vector3=(skeleton.global_basis*pose.basis).get_scale()
			pose.basis=skeleton.global_basis.inverse()*frame.global_basis.orthonormalized()*(wrist_bases[side] as Basis)*Basis.from_scale(size)
			skeleton.set_bone_global_pose(bone,pose)
	var left := PerformanceReach.palm(skeleton, "LeftHand", false)
	var right := PerformanceReach.palm(skeleton, "RightHand", false)
	if left.is_empty() or right.is_empty(): return
	var a: Vector3 = left.center - (left.basis as Basis).y * radius
	var b: Vector3 = right.center - (right.basis as Basis).y * radius
	if a.distance_to(b) < .08: return
	var along := (b - a).normalized()
	# Une hampe tangente aux paumes, pas une droite passant à travers leur peau.
	# Le poignet accompagne l'axe ; le solveur conserve la longueur des deux segments du bras.
	for side: String in ["Left", "Right"]:
		var palm: Dictionary = left if side == "Left" else right
		var normal: Vector3 = (palm.basis as Basis).y
		normal = (normal - along * normal.dot(along)).normalized()
		if normal.length_squared() < .5: continue
		var center := a if side == "Left" else b
		PerformanceReach.touch_surface(skeleton, frame, side, center + normal * radius, 1.,
			false, normal, (palm.basis as Basis).z)
	var forward := -frame.global_basis.z
	var across := (forward - along * forward.dot(along)).normalized()
	if across.length_squared() < .5: return
	var factor := float(item.get_meta("echelle", 1.))
	var basis := Basis(across, along, across.cross(along)) * factor
	item.global_transform = Transform3D(basis, a - basis * grip_local)
	item.force_update_transform()
	for mesh: MeshInstance3D in item.find_children("*", "MeshInstance3D", true, false):
		mesh.force_update_transform()
	contacts = {"Left": a, "Right": b, "ecart": a.distance_to(b)}

static func bind(root: Node3D, skeleton: Skeleton3D, body: Node3D, shaft_radius: float, hold_wrists:bool=false, references:Dictionary={}) -> void:
	if root.has_meta("attache_deux_mains"):
		var previous := instance_from_id(int(root.get_meta("attache_deux_mains"))) as Node
		if is_instance_valid(previous): previous.queue_free()
	var attachment = load("res://game/story/performance_two_hand_prop.gd").new()
	attachment.item = root
	attachment.frame = body
	attachment.radius = shaft_radius
	attachment.stable_wrists = hold_wrists
	for side:String in references:
		var r:Array=references[side]
		attachment.wrist_bases[side]=Basis(Vector3(r[0][0],r[0][1],r[0][2]),Vector3(r[1][0],r[1][1],r[1][2]),Vector3(r[2][0],r[2][1],r[2][2])).orthonormalized()
	var marker := root.find_child("Prise", true, false) as Node3D
	if marker != null: attachment.grip_local = root.to_local(marker.global_position)
	root.top_level = true
	skeleton.add_child(attachment)
	root.set_meta("attache_deux_mains", attachment.get_instance_id())
	attachment._process_modification_with_delta(0.)
	var identity: int = attachment.get_instance_id()
	root.tree_exiting.connect(func():
		var node := instance_from_id(identity) as Node
		if is_instance_valid(node): node.queue_free(), CONNECT_ONE_SHOT)

static func release(root: Node3D) -> void:
	if not root.has_meta("attache_deux_mains"): return
	var previous := instance_from_id(int(root.get_meta("attache_deux_mains"))) as Node
	if is_instance_valid(previous): previous.queue_free()
	root.remove_meta("attache_deux_mains")
