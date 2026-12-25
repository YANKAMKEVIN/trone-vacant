class_name LakeVisionKey
extends RefCounted
## La clé de l'introduction : deux demi-disques gravés, une jonction turquoise et deux tranches.
## Même volume dans les mains, sur le torse et dans la vision du lac ; hauteur voisine de 8 cm.


static var _chest_depths: Dictionary = {}
static var _meshes: Dictionary = {}

static func geometry(cord: bool = true, mirrored: bool = false) -> Node3D:
	var key:=str(cord)+":"+str(mirrored)
	if _meshes.has(key):return (_meshes[key] as PackedScene).instantiate() as Node3D
	var root := Node3D.new()
	root.name = "MoitieCle"
	root.set_meta("relique_aube", true)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("d5b875")
	gold.metallic = 0.55
	gold.roughness = 0.33
	gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	body.set_material(gold)
	_plate(body, mirrored)
	var plate := MeshInstance3D.new()
	plate.mesh = body.commit()
	var rims:=SurfaceTool.new()
	rims.begin(Mesh.PRIMITIVE_TRIANGLES)
	rims.set_material(gold)
	for depth:float in [-.0045,.0045]:
		_arc(rims,.046,.0017,depth,mirrored)
		_arc(rims,.023,.0009,depth,mirrored)
	plate.mesh=rims.commit(plate.mesh as ArrayMesh)
	root.add_child(plate)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("674a27")
	dark.metallic = .25
	dark.roughness = .55
	dark.cull_mode = BaseMaterial3D.CULL_DISABLED
	var engraving := SurfaceTool.new()
	engraving.begin(Mesh.PRIMITIVE_TRIANGLES)
	engraving.set_material(dark)
	for depth:float in [-.00365, .00365]:
		for radius:float in [.018, .026, .039]:
			_etched_arc(engraving, radius, depth, mirrored)
		for angle:float in [PI*.65, PI*.9, PI*1.15, PI*1.4]:
			var center := Vector2(cos(angle), sin(angle))*.031
			var points:Array[Vector2]=[]
			for i in 3:
				var a:=angle+TAU*float(i)/3.0
				points.append(center+Vector2(cos(a),sin(a))*.005)
			for i in 3: _stroke(engraving,points[i],points[(i+1)%3],.0012,depth,mirrored)
	var carving := MeshInstance3D.new()
	carving.mesh = engraving.commit()
	root.add_child(carving)
	var turquoise := StandardMaterial3D.new()
	turquoise.albedo_color = Color("35bbb3")
	turquoise.emission_enabled = true
	turquoise.emission = Color("208c88")
	turquoise.emission_energy_multiplier = .45
	var seam := SurfaceTool.new()
	seam.begin(Mesh.PRIMITIVE_TRIANGLES)
	seam.set_material(turquoise)
	for from_:float in [-.049,.014]:
		_extrude(seam,PackedVector2Array([Vector2(-.0008,from_),Vector2(.0008,from_),Vector2(.0008,from_+.035),Vector2(-.0008,from_+.035)]),.0039)
	var edge := MeshInstance3D.new()
	edge.mesh = seam.commit()
	root.add_child(edge)
	if cord: _cord(root)
	for child:Node in root.get_children():
		if child is MeshInstance3D: child.set_layer_mask_value(CharacterModel.CHARACTER_LAYER,true)
	_cache(key,root)
	return root


## Après les retrouvailles, un seul objet blanc réunit les deux profils complémentaires.
static func united_geometry() -> Node3D:
	if _meshes.has("reunie"):return (_meshes["reunie"] as PackedScene).instantiate() as Node3D
	var root:=Node3D.new()
	root.name="CleReunie"
	root.set_meta("relique_aube", true)
	for mirrored:bool in [false,true]:
		var half:=geometry(false,mirrored)
		root.add_child(half)
		var body:=half.get_child(0) as MeshInstance3D
		var ivory:=body.get_active_material(0).duplicate() as StandardMaterial3D
		ivory.albedo_color=Color("eee8d8")
		ivory.metallic=.3
		body.set_surface_override_material(0,ivory)
		var edge:=half.get_child(2) as MeshInstance3D
		if mirrored:edge.visible=false
		else:
			var glow:=edge.get_active_material(0).duplicate() as StandardMaterial3D
			glow.albedo_color=Color("f1f3eb")
			glow.emission=Color("bcd6d0")
			edge.set_surface_override_material(0,glow)
	_cord(root)
	_cache("reunie",root)
	return root


static func _cache(key:String,root:Node3D) -> void:
	for child:Node in root.find_children("*","",true,false):child.owner=root
	var packed:=PackedScene.new()
	if packed.pack(root)==OK:_meshes[key]=packed


## La même relique suit aussi le corps réel du héros, enfant ou adulte.
static func create(figure: Node3D, mirrored: bool = false, worn: bool = false, united: bool = false) -> Node3D:
	var skeleton := figure.get("skeleton") as Skeleton3D
	if skeleton == null: return null
	var neck := DialoguePose.bone_of(skeleton, "Neck")
	if neck < 0: return null
	var root := united_geometry() if united else geometry(true, mirrored)
	var holder := BoneAttachment3D.new()
	var anchor := DialoguePose.bone_of(skeleton, "Spine2") if worn else neck
	holder.bone_idx = anchor
	skeleton.add_child(holder)
	holder.add_child(root)
	var frame := CharacterOutfit._relative(skeleton, figure) * skeleton.get_bone_global_rest(neck)
	var size_ := clampf(frame.origin.y / 1.05, .8, 1.6)
	var chest := frame.origin + (Vector3(0, -0.12, -0.14) * size_ if worn else Vector3(0, -0.07, -0.23))
	if worn: chest.z = _surface_depth(figure, chest.y, chest.z)
	var base := CharacterOutfit._relative(skeleton, figure) * skeleton.get_bone_global_rest(anchor)
	var scale_ := Vector3.ONE * 0.8
	root.transform = base.affine_inverse() * Transform3D(Basis().scaled(scale_), chest)
	return root


## Mesure une fois la surface réelle du vêtement ; un recul fixe peut enfouir la clé dans une cape.
static func _surface_depth(figure: Node3D, height: float, fallback: float) -> float:
	var key:=str(figure.get("model_path"))+":"+str(snappedf(height,.001))
	if _chest_depths.has(key): return float(_chest_depths[key])
	var depth:=INF
	var model:=figure.get("model") as Node3D
	if model==null:return fallback
	for mesh:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var parent:Node=mesh
		var relic:=false
		while parent!=null and parent!=figure:
			if parent.has_meta("relique_aube"):relic=true;break
			parent=parent.get_parent()
		if relic or mesh.mesh==null:continue
		var frame:=CharacterOutfit._relative(mesh,figure)
		for surface in mesh.mesh.get_surface_count():
			var vertices:PackedVector3Array=mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for vertex:Vector3 in vertices:
				var point:=frame*vertex
				if absf(point.y-height)<.025 and absf(point.x)<.045:depth=minf(depth,point.z)
	var value:=fallback if is_inf(depth) else depth-.008
	_chest_depths[key]=value
	return value


## Un insert de transmission pose le volume dans la paume, et non devant le poignet.
static func in_hand(skeleton: Skeleton3D, hand: String, mirrored: bool = false) -> Node3D:
	var bone := DialoguePose.bone_of(skeleton, hand)
	var index := DialoguePose.bone_of(skeleton, hand + "Index1")
	var thumb := DialoguePose.bone_of(skeleton, hand + "Thumb1")
	if bone < 0 or index < 0 or thumb < 0: return null
	var wrist := skeleton.global_transform * skeleton.get_bone_global_rest(bone)
	var forward := ((skeleton.global_transform * skeleton.get_bone_global_rest(index)).origin - wrist.origin).normalized()
	var lateral := (skeleton.global_transform * skeleton.get_bone_global_rest(thumb)).origin - wrist.origin
	lateral = (lateral - forward * lateral.dot(forward)).normalized() * (-1.0 if hand.begins_with("Left") else 1.0)
	var normal := forward.cross(lateral).normalized()
	var center := wrist.origin.lerp((skeleton.global_transform * skeleton.get_bone_global_rest(index)).origin, 0.5) + normal * 0.022
	var holder := BoneAttachment3D.new()
	holder.bone_idx = bone
	skeleton.add_child(holder)
	var root := geometry(false, mirrored)
	holder.add_child(root)
	var scale_ := Vector3.ONE * 0.8
	root.transform = wrist.affine_inverse() * Transform3D(Basis(lateral, forward, -normal).scaled(scale_), center)
	return root


static func _plate(surface:SurfaceTool, mirrored:bool) -> void:
	var points:=PackedVector2Array()
	for i in 25:
		var angle:=PI*.5+PI*float(i)/24.0
		points.append(Vector2(cos(angle)*.05*(-1 if mirrored else 1),sin(angle)*.05))
	# Les deux bords ont le même profil : le creux de droite reçoit le tenon de gauche.
	for point:Vector2 in [Vector2(0,-.013),Vector2(.007,-.01),Vector2(.011,-.004),Vector2(.011,.004),Vector2(.007,.01),Vector2(0,.013)]:points.append(point)
	_extrude(surface,points,.0035)
	var sign_:float=-1.0 if mirrored else 1.0
	_extrude(surface,PackedVector2Array([Vector2(-.045*sign_,-.006),Vector2(-.08*sign_,-.006),Vector2(-.08*sign_,.006),Vector2(-.045*sign_,.006)]),.0035)


static func _extrude(surface:SurfaceTool, points:PackedVector2Array, depth:float) -> void:
	var triangles:=Geometry2D.triangulate_polygon(points)
	var area:=0.0
	for i in points.size():area+=points[i].cross(points[(i+1)%points.size()])
	for z:float in [-depth,depth]:
		for i in range(0,triangles.size(),3):
			var a:=points[triangles[i]]
			var b:=points[triangles[i+1]]
			var c:=points[triangles[i+2]]
			_triangle(surface,Vector3(a.x,a.y,z),Vector3(b.x,b.y,z),Vector3(c.x,c.y,z),Vector3(0,0,signf(z)))
	for i in points.size():
		var a:=Vector3(points[i].x,points[i].y,-depth)
		var b:=Vector3(points[(i+1)%points.size()].x,points[(i+1)%points.size()].y,-depth)
		var thick:=Vector3(0,0,depth*2)
		var normal:=(b-a).cross(thick).normalized()*signf(area)
		_triangle(surface,a,b,b+thick,normal)
		_triangle(surface,a,b+thick,a+thick,normal)


## Godot attend des faces horaires : une normale correcte ne compense pas un ordre inversé.
static func _triangle(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,normal:Vector3) -> void:
	var points:Array[Vector3]=[a,b,c]
	if (b-a).cross(c-a).dot(normal)>0:points.reverse()
	for point:Vector3 in points:
		surface.set_normal(normal)
		surface.add_vertex(point)


static func _arc(surface:SurfaceTool, radius:float, tube:float, z:float, mirrored:bool) -> void:
	for i in 24:
		for j in 6:
			var vertices:Array[Vector3]=[]
			var normals:Array[Vector3]=[]
			for uv:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
				var angle:=PI*.5+PI*float(i+uv.x)/24.0
				var cross_:=TAU*float(j+uv.y)/6.0
				var normal:=Vector3(cos(angle)*cos(cross_),sin(angle)*cos(cross_),sin(cross_))
				var vertex:=Vector3(cos(angle)*radius,sin(angle)*radius,z)+normal*tube
				if mirrored:vertex.x=-vertex.x;normal.x=-normal.x
				vertices.append(vertex)
				normals.append(normal)
				if vertices.size()==3:
					if (vertices[1]-vertices[0]).cross(vertices[2]-vertices[0]).dot(normals[0]+normals[1]+normals[2])>0:
						vertices.reverse();normals.reverse()
					for k in 3:
						surface.set_normal(normals[k]);surface.add_vertex(vertices[k])
					vertices.clear();normals.clear()


static func _etched_arc(surface:SurfaceTool, radius:float, z:float, mirrored:bool) -> void:
	for i in 24:
		var a:=PI*.5+PI*float(i)/24.0
		var b:=PI*.5+PI*float(i+1)/24.0
		_stroke(surface,Vector2(cos(a),sin(a))*radius,Vector2(cos(b),sin(b))*radius,.0012,z,mirrored)


static func _stroke(surface:SurfaceTool,a:Vector2,b:Vector2,width:float,z:float,mirrored:bool) -> void:
	var side:=(b-a).orthogonal().normalized()*width*.5
	var points:Array[Vector3]=[]
	for point:Vector2 in [a-side,b-side,b+side,a+side]:points.append(Vector3(-point.x if mirrored else point.x,point.y,z))
	_triangle(surface,points[0],points[1],points[2],Vector3(0,0,signf(z)))
	_triangle(surface,points[0],points[2],points[3],Vector3(0,0,signf(z)))


static func _cord(root: Node3D) -> void:
	var cord := StandardMaterial3D.new()
	cord.albedo_color = Color("503e28")
	cord.roughness = 0.9
	for side: float in [-1.0, 1.0]:
		var from := Vector3(side * 0.055, 0.09, 0.02)
		var to := Vector3(-0.006, 0.048, 0)
		var thread := CylinderMesh.new()
		thread.top_radius = 0.0015
		thread.bottom_radius = 0.0015
		thread.height = from.distance_to(to)
		thread.radial_segments = 5
		var strand := MeshInstance3D.new()
		strand.mesh = thread
		strand.material_override = cord
		strand.position = (from + to) * 0.5
		strand.quaternion = Quaternion(Vector3.UP, (to - from).normalized())
		root.add_child(strand)
