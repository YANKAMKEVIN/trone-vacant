extends GutTest
const Probe=preload("res://tests/helpers/skin_contact_probe.gd")
func test_relative_and_normalized_morphs_match_the_displayed_skinned_vertices():
 for mode:int in [Mesh.BLEND_SHAPE_MODE_RELATIVE,Mesh.BLEND_SHAPE_MODE_NORMALIZED]:
  var root:=Node3D.new();root.position=Vector3(4,0,0);add_child_autofree(root)
  var rig:=Skeleton3D.new();rig.name="Rig";rig.add_bone("Head");root.add_child(rig)
  rig.set_bone_pose_position(0,Vector3(0,2,0))
  var base:=PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.UP])
  var a:Array=[];a.resize(Mesh.ARRAY_MAX);a[Mesh.ARRAY_VERTEX]=base
  a[Mesh.ARRAY_BONES]=PackedInt32Array([0,0,0,0,0,0,0,0,0,0,0,0]);a[Mesh.ARRAY_WEIGHTS]=PackedFloat32Array([1,0,0,0,1,0,0,0,1,0,0,0]);a[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2])
  var shape:Array=[];shape.resize(Mesh.ARRAY_MAX)
  var offsets:=PackedVector3Array()
  for point:Vector3 in base:offsets.append(point+Vector3.BACK if mode==Mesh.BLEND_SHAPE_MODE_NORMALIZED else Vector3.BACK)
  shape[Mesh.ARRAY_VERTEX]=offsets
  var resource:=ArrayMesh.new();resource.blend_shape_mode=mode;resource.add_blend_shape("correctif");resource.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[shape])
  var mesh:=MeshInstance3D.new();mesh.mesh=resource;mesh.skeleton=NodePath("../Rig")
  var skin:=Skin.new();skin.add_bind(0,Transform3D.IDENTITY);mesh.skin=skin;root.add_child(mesh)
  var probe:=Probe.new();probe.model=root;probe.region="Head";rig.add_child(probe)
  for value:float in [0.,.5,1.]:
   mesh.set_blend_shape_value(0,value);probe.requested=true;probe._process_modification_with_delta(0.)
   assert_eq(probe.points.size(),3);assert_eq(probe.triangles.size(),1)
   for i in base.size():assert_lt((probe.points[i] as Vector3).distance_to(base[i]+Vector3(4,2,value)),.00001)
   assert_lt(probe.rest_error,.00001,"les correctifs ne modifient pas le contrôle des liaisons au repos")
  root.free()
