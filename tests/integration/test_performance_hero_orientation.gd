extends GutTest
const Pathing=preload("res://game/story/performance_hero_path.gd")
func test_facing_uses_the_real_recipient_from_each_actual_start_without_moving_the_hero():
 var names:=HeroNames.flags;var state:=Boot.debug_state("chapitre4_region")
 state.flags["ch4.etape"]="fievre_kossa";state.position=Vector3(109.8,0,78.8)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 var target:Dictionary=StagingCast.find(place,place.story.cast,"adjo");assert_false(target.is_empty())
 for start:Vector2 in [Vector2(109.8,78.8),Vector2(113.2,79.8),Vector2(110.8,81.4)]:
  place.player.position=Vector3(start.x,place.layout.ground_y(start.x,start.y),start.y);place.player.facing=.7
  var spec:={"debut_heros_courant":true,"heros":{"sika":[{"position":[0,0],"yaw":0},{"position":[0,0],"yaw":33,"depuis_joueur":true,"vers_acteur":"adjo"}]}}
  Pathing.prepare(place,spec)
  assert_eq(spec.heros.sika[1].position,[start.x,start.y],"le virage ne téléporte pas le héros")
  var toward:Vector3=(target.frame as Node3D).global_position-place.player.global_position
  var angle:=deg_to_rad(float(spec.heros.sika[1].yaw));var facing:=Vector3(-sin(angle),0,-cos(angle))
  toward.y=0;assert_gt(facing.dot(toward.normalized()),.999)
  assert_almost_eq(float(spec.heros.sika[0].yaw),rad_to_deg(.7),.0001,"le départ réel est conservé")
 var ordinary:={"debut_heros_courant":true,"heros":{"sika":[{"position":[0,0],"yaw":0},{"position":[1,2],"yaw":33}]}}
 Pathing.prepare(place,ordinary);assert_eq(ordinary.heros.sika[1].yaw,33,"les anciennes prises ne changent pas")
 ordinary.heros.sika[1].vers_acteur="acteur_absent";Pathing.prepare(place,ordinary);assert_eq(ordinary.heros.sika[1].yaw,33)
 target.clear();place.free();await wait_process_frames(4)
 HeroNames.flags=names
