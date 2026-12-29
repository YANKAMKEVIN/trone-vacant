extends SkeletonModifier3D
## Mesure les sommets réellement déformés, après JeuCorps ; vérifie le repère au repos.
var model: CharacterModel
var place: Place
var region := "LeftHand"
var minimum := INF
var palm_minimum := INF
var rest_error := 0.
var vertices := 0
func _process_modification_with_delta(_delta: float) -> void:
 minimum = INF
 palm_minimum = INF
 rest_error = 0.
 vertices = 0
 var skeleton := get_skeleton()
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  if mesh.skin == null or mesh.mesh == null:continue
  var skin := mesh.skin
  var bones: Array[int] = []
  for i in skin.get_bind_count():
   var bone := skin.get_bind_bone(i)
   if bone < 0:bone = skeleton.find_bone(str(skin.get_bind_name(i)))
   bones.append(bone)
  for surface in mesh.mesh.get_surface_count():
   var arrays := mesh.mesh.surface_get_arrays(surface)
   var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
   var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
   var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
   if positions.is_empty() or joints.is_empty():continue
   var influences := int(joints.size()/positions.size())
   for v in positions.size():
    var dominant := -1
    var strongest := -1.
    for i in influences:
     var slot := v*influences+i
     if weights[slot] > strongest:
      strongest = weights[slot]
      dominant = bones[joints[slot]]
    if dominant < 0:continue
    var bone_name := skeleton.get_bone_name(dominant)
    if not bone_name.contains(region):continue
    var current := Vector3.ZERO
    var original := Vector3.ZERO
    for i in influences:
     var slot := v*influences+i
     if weights[slot] <= 0.:continue
     var binding := joints[slot]
     var bone := bones[binding]
     if bone < 0:continue
     current += (skeleton.get_bone_global_pose(bone)*skin.get_bind_pose(binding)*positions[v])*weights[slot]
     original += (skeleton.get_bone_global_rest(bone)*skin.get_bind_pose(binding)*positions[v])*weights[slot]
    rest_error = maxf(rest_error,(skeleton.global_transform*original).distance_to(mesh.global_transform*positions[v]))
    var local := place.to_local(skeleton.global_transform*current)
    var height := local.y-place.layout.ground_y(local.x,local.z)
    minimum = minf(minimum,height)
    if bone_name.ends_with(region):palm_minimum = minf(palm_minimum,height)
    vertices += 1
