extends GutTest
## Le décor carcéral ne ferme ni le chemin de Mariam ni les plans du combat.

func test_geoles_props_leave_the_rescue_path_and_combat_views_clear() -> void:
 var names:=HeroNames.flags
 var state:=Boot.debug_state("chapitre12_capitale")
 state.place="geoles_palais"
 state.position=Vector3(0,0,10)
 for trigger:Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 var place:=Place.create(state)
 add_child_autofree(place)
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 var field:=place.get_node("Rencontres") as EncounterField
 field.set_physics_process(false)
 await wait_physics_frames(3)
 var meshes:Array[MeshInstance3D]=[]
 for body in place.get_node("Salle/Objets").get_children():
  meshes.append_array(body.find_children("*","MeshInstance3D",true,false))
 var blocked_path:=0
 for mesh:MeshInstance3D in meshes:
  var inv:=mesh.global_transform.affine_inverse()
  var ray:=mesh.mesh.generate_triangle_mesh()
  if ray!=null and not ray.intersect_segment(inv*Vector3(0,.8,10),inv*Vector3(0,.8,-6.4)).is_empty():blocked_path+=1
 assert_eq(blocked_path,0,"le passage vers Mariam reste ouvert")
 field.engage(field.group("geoles"),"normal")
 var scene:=field.battle_scene
 var stage:=scene.stage
 var plans:Array[Dictionary]=[]
 for ally:Combatant in scene.battle.side_of(Combatant.ALLY):
  for enemy:Combatant in scene.battle.side_of(Combatant.ENEMY):
   plans.append({"camera":stage.turn_frame(ally.uid,scene.battle),"target":enemy.uid})
   plans.append({"camera":stage.contact_frame(ally.uid,enemy.uid,scene.battle),"target":ally.uid})
 var blocked:=0
 var triangles:Dictionary={}
 for plan:Dictionary in plans:
  var target:=stage.figure(str(plan.target))
  var begin:=stage.to_global((plan.camera as Transform3D).origin)
  var end:=target.global_position+Vector3.UP*float(target.get_meta("taille"))*.9
  for mesh:MeshInstance3D in meshes:
   var inv:=mesh.global_transform.affine_inverse()
   var from:=inv*begin
   var to:=inv*end
   if mesh.get_aabb().intersects_segment(from,to)==null:continue
   if not triangles.has(mesh.mesh):triangles[mesh.mesh]=mesh.mesh.generate_triangle_mesh()
   var ray:TriangleMesh=triangles[mesh.mesh]
   if ray!=null and not ray.intersect_segment(from,to).is_empty():blocked+=1
 assert_eq(blocked,0,"les objets ne masquent aucun sujet des 24 plans de tour/contact")
 var gi:=place.get_node_or_null(BakedLight.NODE_NAME) as LightmapGI
 assert_not_null(gi,"la lumière cuite est chargée")
 if gi!=null:
  for i in gi.light_data.get_user_count():assert_not_null(gi.get_node_or_null(gi.light_data.get_user_path(i)),"volume cuit retrouvé")
 place.free()
 HeroNames.flags=names
