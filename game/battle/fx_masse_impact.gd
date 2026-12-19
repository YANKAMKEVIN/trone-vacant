class_name FxMasseImpact
extends Node3D
## Choc, fracture et impulsion : formes fines au vrai contact, sans aléa de combat.
const PATH := "res://data/battle/impacts_masse_3d.json"
const KINDS := ["choc_masse","fracture_masse","tambour_masse"]
var kind := ""
var spec: Dictionary
var shards: Array[MeshInstance3D] = []
var directions: Array[Vector3] = []
var rings: Array[MeshInstance3D] = []
var light: OmniLight3D
var reduced := false

static func dispatch(fx: BattleFx,kind: String,at: Vector3,from: Vector3,color: Color) -> bool:
	if not kind in KINDS: return false
	var node := FxMasseImpact.new()
	node.name = "ImpactMasse"
	node.kind = kind
	node.spec = DataFile.load_dict(PATH)[kind]
	node.reduced = fx.reduced_motion
	fx.add_child(node)
	node.position = at
	var eye := fx.to_local(fx.camera.global_position)-at if is_instance_valid(fx.camera) else Vector3(1,1,1)
	eye = eye.normalized()
	var right := Vector3.UP.cross(eye).normalized()
	if right.length_squared()<.001: right=Vector3.RIGHT
	var up := eye.cross(right).normalized()
	var toward := at-from
	var sign_ := -1.0 if toward.dot(right)<0 else 1.0
	var detail := bool(fx.load.get("detail",false))
	var count := int(node.spec.fragments if detail else node.spec.fragments_bas)
	for i in count:
		var angle := TAU*float(i)/count+.25
		var direction := (right*cos(angle)+up*sin(angle)).normalized()
		var shape := MeshInstance3D.new()
		shape.mesh = _facet(float(node.spec.longueur_m),float(node.spec.largeur_m)) if bool(node.spec.facettes) \
			else FxMeshes.thrust(float(node.spec.longueur_m),float(node.spec.largeur_m))
		var across := eye.cross(direction).normalized()
		shape.basis = Basis(direction,across,eye)
		shape.material_override = _material(Color(str(node.spec.coeur)) if i==0 else
			Color(str(node.spec.couleur)).lerp(color,.35))
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(shape)
		node.shards.append(shape)
		node.directions.append(direction+right*sign_*.12)
	for i in int(node.spec.anneaux if detail else node.spec.anneaux_bas):
		var ring := MeshInstance3D.new()
		ring.mesh = FxMeshes.ring(.94,.97,1.0,true,24 if detail else 12)
		ring.basis = Basis(right,up,eye)
		ring.material_override = _material(Color(str(node.spec.couleur)).lerp(color,.35))
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(ring)
		node.rings.append(ring)
	if bool(fx.load.get("lumieres",false)) and not node.reduced:
		node.light = OmniLight3D.new()
		node.light.light_color = Color(str(node.spec.couleur)).lerp(color,.35)
		node.light.omni_range = float(node.spec.portee_m)
		node.light.shadow_enabled = false
		node.add_child(node.light)
	node.advance(0)
	var tween := node.create_tween()
	tween.tween_method(node.advance,0.0,1.0,float(node.spec.duree_s)/fx.speed)
	tween.tween_callback(node.queue_free)
	return true

static func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = color
	return mat

## Éclat épais à trois faces : une petite matière d’armure, pas une étoile blanche.
static func _facet(length_: float,width: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := [Vector3(-length_*.5,0,0),Vector3(length_*.5,0,0),
		Vector3(0,width*.5,0),Vector3(0,0,width*.3)]
	for triangle in [[0,2,3],[2,1,3],[1,0,3]]:
		for i in 3:
			st.set_color(Color(1,1,1,.65 if i==0 else 1.0))
			st.add_vertex(points[triangle[i]])
	return st.commit()

func advance(k: float) -> void:
	var ease := 1.0-pow(1.0-k,2)
	var radius := lerpf(float(spec.rayon_m),float(spec.expansion_m),ease)
	var alpha := pow(1.0-k,2)*float(spec.alpha_reduit if reduced else spec.alpha)
	for i in shards.size():
		shards[i].position = directions[i]*radius-Vector3.UP*float(spec.chute_m)*k*k
		shards[i].scale = Vector3.ONE*lerpf(1.0,.45,k)
		(shards[i].material_override as StandardMaterial3D).albedo_color.a = alpha
	for i in rings.size():
		var phase := clampf((k-i*.12)/maxf(.01,1.0-i*.12),0.0,1.0)
		var size_ := lerpf(.05,float(spec.expansion_m),1.0-pow(1.0-phase,2))
		rings[i].scale = Vector3(size_,size_*.65,size_)
		(rings[i].material_override as StandardMaterial3D).albedo_color.a = sin(PI*phase)*alpha*.55
	if light!=null: light.light_energy=pow(1.0-k,2)*float(spec.lumiere)
