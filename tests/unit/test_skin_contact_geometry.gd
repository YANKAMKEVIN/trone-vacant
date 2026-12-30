extends GutTest
## Un contrôle de contact ne peut prendre un bord éloigné pour l’intérieur d’un corps.
const Gap:=preload("res://tests/helpers/skin_surface_gap.gd")
const Crossings:=preload("res://tests/helpers/skin_intersections.gd")
class Patch extends Node:
 var points: Array=[]
 var triangles: Array=[]
 var groups: Array=[]
 var side: String="Left"
func _patch(points: Array,triangles: Array) -> Patch:
 var patch:=Patch.new();patch.points=points;patch.triangles=triangles
 for point in points:patch.groups.append("LeftHand")
 add_child_autofree(patch);return patch
func test_a_distant_curved_edge_is_not_a_local_penetration_but_a_near_penetration_is() -> void:
 var receiver:=_patch([],[[Vector3(-1,0,-1),Vector3(1,0,-1),Vector3(0,0,1)]])
 var hand:=_patch([Vector3(0,.005,0),Vector3(0,-.08,0)],[])
 var report:=Gap.measure(hand,receiver,Vector3.ZERO,Vector3.UP)
 assert_almost_eq(float(report.signed_minimum),-.08,.00001)
 assert_almost_eq(float(report.contact_signed_minimum),.005,.00001)
 hand.points.append(Vector3(0,-.006,0));hand.groups.append("LeftHandIndex1")
 report=Gap.measure(hand,receiver,Vector3.ZERO,Vector3.UP)
 assert_almost_eq(float(report.contact_signed_minimum),-.006,.00001)
func test_triangle_edges_cross_the_real_receiver_in_either_winding() -> void:
 var floor: Array=[Vector3(-1,0,-1),Vector3(1,0,-1),Vector3(0,0,1)]
 var receiver:=_patch([],[floor])
 var hand:=_patch([],[[Vector3(0,.02,0),Vector3(.1,-.02,0),Vector3(-.1,-.02,0)]])
 assert_eq(int(Crossings.measure(hand,receiver).crossings),2)
 floor.reverse();receiver.triangles=[floor]
 assert_eq(int(Crossings.measure(hand,receiver).crossings),2)
 hand.triangles=[[Vector3(0,.02,0),Vector3(.1,.02,0),Vector3(-.1,.02,0)]]
 assert_eq(int(Crossings.measure(hand,receiver).crossings),0)
