extends Node3D
## Une moitié de clé reste reliée au cou de l’enfant pendant son inspection.
## Les attaches suivent les vrais os, y compris pendant une réplique tenue.
var item: Node3D
var hand: BoneAttachment3D
var neck: BoneAttachment3D
var strands: Array[MeshInstance3D] = []
var spec: Dictionary
var phase := -1
var attachment: SkeletonModifier3D

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var node: Node3D = take.objects.get(key,{}).get("node")
	if not is_instance_valid(node):
		for old: Node in take.place.get_children():
			if old is ScenePerformance and old!=take and old.objects.has(key):
				node=old.objects[key].get("node");old.objects.erase(key)
				if is_instance_valid(node):
					node.reparent(take)
					if is_instance_valid(node.attachment):
						var skeleton:Node=node.attachment.get_parent()
						skeleton.move_child(node.attachment,skeleton.get_child_count()-1)
					break
		if not is_instance_valid(node):
			node=load("res://game/story/performance_pendant.gd").new()
			take.add_child(node)
			if not node.build(take,phases[0]):node.queue_free();return
		take.objects[key]={"node":node,"phase":0}
	var index:=0
	for i in phases.size():
		if float(phases[i].temps)<=at:index=i
	if node.phase==index:return
	node.phase=index
	var shown:=bool(phases[index].get("visible",true))
	node.item.visible=shown
	for strand: MeshInstance3D in node.strands:strand.visible=shown

func build(take: ScenePerformance, data: Dictionary) -> bool:
	spec=data
	var adult:=StagingCast.find(take.place,take.place.story.cast,str(data.acteur))
	var child:=StagingCast.find(take.place,take.place.story.cast,str(data.enfant))
	if adult.get("skeleton")==null or child.get("skeleton")==null:return false
	item=LakeVisionKey.in_hand(adult.skeleton,"RightHand",true)
	if item==null:return false
	hand=item.get_parent()
	neck=BoneAttachment3D.new()
	neck.bone_idx=DialoguePose.bone_of(child.skeleton,"Neck")
	(child.skeleton as Skeleton3D).add_child(neck)
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("503e28");material.roughness=.9
	for i in 2:
		var strand:=MeshInstance3D.new();var mesh:=CylinderMesh.new()
		mesh.height=1.;mesh.top_radius=.0015;mesh.bottom_radius=.0015;mesh.radial_segments=5
		strand.mesh=mesh;strand.material_override=material
		strand.layers=3;add_child(strand);strands.append(strand)
	attachment=load("res://game/story/performance_pendant_attachment.gd").new()
	attachment.owner_pendant=self
	(adult.skeleton as Skeleton3D).add_child(attachment)
	return true

func draw_cord(end: Vector3) -> void:
	if not is_instance_valid(item) or not is_instance_valid(neck):return
	for i in 2:
		var start:=neck.global_position+Vector3((i-.5)*.09,-.015,0)
		var direction:=end-start
		if direction.length()<.001:continue
		strands[i].global_position=(start+end)*.5
		strands[i].quaternion=Quaternion(Vector3.UP,direction.normalized())
		strands[i].scale=Vector3(1,direction.length(),1)

func _notification(what: int) -> void:
	if what!=NOTIFICATION_PREDELETE:return
	if is_instance_valid(attachment):attachment.queue_free()
	if is_instance_valid(hand):hand.queue_free()
	if is_instance_valid(neck):neck.queue_free()
