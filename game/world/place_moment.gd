extends RefCounted
## Changement d'heure sous un carton opaque : mêmes corps, sol, récit et contrôle.
## Seuls le ciel et les systèmes dérivés du moment sont reconstruits.

static func apply(place:Place,moment:String)->bool:
 if not moment in ClimateCatalog.shared().moments:return false
 var problems:Array[String]=[]
 var wanted:=PlaceClimate.with_saved_moment(place.climate_override,moment)
 var climate:=PlaceClimate.conditions(ClimateCatalog.shared(),place.layout.data.get("climat",{}),wanted,place.state.flags,problems)
 if climate.is_empty() or not problems.is_empty():return false
 place.state.moment=moment
 if climate==place.climate:return true
 for node:Node in [place.sky,place.far,place.ambience,place.ground,place.life,place.fauna]:_discard(node)
 for name:String in ["Lumieres",VillageGlow.NODE_NAME,BakedLight.NODE_NAME]:_discard(place.get_node_or_null(name))
 place.sky=null;place.far=null;place.ambience=null;place.ground=null;place.life=null;place.fauna=null
 place.climate=climate
 var outdoor:=not bool(climate.interieur)
 RoomLighting.build(place.layout,place,outdoor,str(climate.moment))
 VillageGlow.build(place.layout,place,str(climate.moment))
 BakedLight.attach(place.layout,place,str(climate.moment))
 if outdoor:
  place.sky=ClimateSky.create(climate,Graphics.tier);place.add_child(place.sky)
  place.sky.follow(place.player);KitWind.set_sky(place.sky.profile)
  RunningWater.rain(place.get_node_or_null("Salle/EauVive"),place.sky.profile.effets)
  place.far=FarScenery.create(place.layout.data,place.sky.profile)
  if place.far!=null:
   place.add_child(place.far);FarEdge.build(place.layout,place.far,place.far)
  place.ambience=AmbiencePlayer.create(climate);place.add_child(place.ambience)
 place.ground=ClimateGround.create(place)
 if place.ground!=null:
  place.add_child(place.ground);place.ground.refresh()
 place.life=VillageLife.attach(place);place.fauna=FaunaLayer.attach(place)
 Graphics.apply_to_scene(place)
 var energy:=place.get_node_or_null("Energie") as RegionEnergy
 if energy!=null:energy.refresh_lighting()
 return true

static func _discard(node:Node):
 if not is_instance_valid(node):return
 if node.get_parent()!=null:node.get_parent().remove_child(node)
 node.queue_free()
