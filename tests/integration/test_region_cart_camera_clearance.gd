extends GutTest
## Les charrettes du grenier et du siège restent hors des plans du combat.

func test_region_cart_volumes_do_not_contain_the_combat_camera() -> void:
 var names:=HeroNames.flags
 for row:Dictionary in [
  {"room":"gue_region","start":"chapitre11_region","group":"grenier_chacals","carts":["charrette_sel"]},
  {"room":"capitale_region","start":"chapitre14_region","group":"plaine_centre","carts":["chariot","chariot_1"]},
  {"room":"capitale_region","start":"chapitre14_region","group":"modou","carts":["chariot","chariot_1"]},
  {"room":"capitale_region","start":"chapitre14_region","group":"montee","carts":["port_charrette"]},
  {"room":"capitale_region","start":"chapitre14_region","group":"kouassi","carts":["port_charrette"]},
  {"room":"capitale_region","start":"chapitre14_region","group":"kouassi_seule","carts":["port_charrette"]}]:
  var state:=Boot.debug_state(row.start)
  state.place=row.room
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
  field.engage(field.group(row.group),"normal")
  var scene:=field.battle_scene
  var stage:=scene.stage
  var director:=scene.director
  var frames:Array[Transform3D]=[stage.base_frame(scene.battle)]
  for ally:Combatant in scene.battle.side_of(Combatant.ALLY):
   frames.append(stage.turn_frame(ally.uid,scene.battle))
   for actor:Combatant in scene.battle.side_of(Combatant.ENEMY):
    var tech:=str(scene.battle.catalog.fighters[actor.base_id].frapper)
    var plan:=director.plan_of({"type":"action","uid":actor.uid,"technique":tech,"cibles":[ally.uid]})
    var gesture:=str(plan.geste)
    if gesture in ["melee","estoc","charge_longue"]:
     frames.append(stage.contact_frame(ally.uid,actor.uid,scene.battle))
    else:
     var focus:=director._focus(gesture,actor.uid,ally.uid)
     frames.append(director.cam.cleared(director.cam.frame(director.staging.camera_shot(str(plan.camera)),focus,stage.figure(actor.uid).position),focus))
  assert_gte(frames.size(),3,"les vrais plans de combat sont présents")
  var intrusions:=0
  for id:String in row.carts:
   var cart:=place.get_node_or_null("Salle/Batisses/"+id)
   assert_not_null(cart,"la charrette réelle est chargée : "+id)
   if cart==null:continue
   for frame:Transform3D in frames:
    var eye:=stage.to_global(frame.origin)
    for mesh:MeshInstance3D in cart.find_children("*","MeshInstance3D",true,false):
     if (mesh.global_transform*mesh.get_aabb()).grow(.15).has_point(eye):intrusions+=1
  assert_eq(intrusions,0,"%s/%s : caméra hors des charrettes"%[row.room,row.group])
  place.free()
 HeroNames.flags=names
