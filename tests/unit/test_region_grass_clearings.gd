extends GutTest
class RecordedGrass extends RegionGrass:
 var points:Array[Transform3D]=[]
 func _field(places:Array[Transform3D],mesh:Mesh,material:Material,corner:Vector2) -> MultiMeshInstance3D:
  for place:Transform3D in places:points.append(place)
  return super._field(places,mesh,material,corner)

var tier:String
var overrides:Dictionary
func before_each():
 tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true);Graphics.setup("haut")
func after_each():
 Graphics.tier=tier;Graphics.overrides=overrides
func _grass(field:bool,areas:Array=[]) -> RecordedGrass:
 var map:=RegionMap.new();map.side=41;map.step=1.;map.heights.resize(41*41);map.heights.fill(0.)
 var image:=Image.create(64,64,false,Image.FORMAT_RGBA8);image.fill(Color(0,.8 if field else 0.,0,1))
 var grass:=RecordedGrass.new();add_child_autofree(grass)
 grass.setup(map,image,null,{"pied":"2f4a22","vides":areas});grass._retune()
 return grass
func _points(grass:RecordedGrass) -> Array[Transform3D]:
 grass._sow(Vector2i.ZERO)
 return grass.points
func test_grass_and_millet_are_cleared_without_changing_the_other_seeded_plants():
 for field:bool in [false,true]:
  var baseline:=_grass(field);var cleared:=_grass(field,[{"centre":[5,5],"taille":[5,5]}])
  var original:=_points(baseline);var actual:=_points(cleared);var expected:Array[Transform3D]=[]
  for transform:Transform3D in original:
   var point:=transform.origin
   if absf(point.x-5.)>2.5 or absf(point.z-5.)>2.5:expected.append(transform)
  assert_gt(original.size(),30);assert_lt(actual.size(),original.size())
  assert_eq(actual,expected,"les plantes hors de la natte gardent leur place et leur tirage")
  assert_eq(cleared.grass.get_shader_parameter("pied"),Color("2f4a22"),"palette conservée")
func test_rotated_rectangles_use_the_same_axes_as_the_world():
 var grass:=RegionGrass.new();add_child_autofree(grass)
 grass.bare_areas=[{"centre":[0,0],"taille":[4,1],"yaw_deg":30}]
 var angle:=deg_to_rad(30.)
 assert_true(grass._bare(Vector2(1.5*cos(angle),-1.5*sin(angle))))
 assert_false(grass._bare(Vector2(.8*sin(angle),.8*cos(angle))))
func test_empty_or_invalid_clearings_leave_the_world_unchanged():
 var grass:=RegionGrass.new();add_child_autofree(grass)
 assert_false(grass._bare(Vector2.ZERO))
 grass.bare_areas=[{}, {"centre":[0],"taille":[4,4]}, {"centre":[0,0],"taille":[-1,4]}]
 assert_false(grass._bare(Vector2.ZERO))
