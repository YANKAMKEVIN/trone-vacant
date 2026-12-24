extends GutTest
## La formation du couloir respecte son volume réel, sans élargir le palais du prologue.

func test_corridor_fighters_and_camera_stay_inside_the_room() -> void:
	var flags:=HeroNames.flags
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(1170,540)
	viewport.own_world_3d=true
	add_child_autofree(viewport)
	var state:=Boot.debug_state("chapitre13_region")
	state.place="couloir_sans_lune"
	state.position=Vector3(0,0,12.5)
	state.flags["ch13.etape"]="couloir"
	for trigger:Dictionary in StoryCatalog.triggers(state.place):
		if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
	ChapterCards.mark_seen(state.flags)
	var place:=Place.create(state)
	viewport.add_child(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	var field:=place.get_node("Rencontres") as EncounterField
	field.set_physics_process(false)
	await wait_physics_frames(5)
	field.engage(field.group("garde_couloir"),"normal")
	var scene:=field.battle_scene
	var stage:=scene.stage
	var half_width:=float(place.layout.data.size.width)*.5
	var half_depth:=float(place.layout.data.size.depth)*.5
	var cameras:Array[Transform3D]=[stage.base_frame(scene.battle)]
	for fighter:Combatant in scene.battle.fighters:
		if not fighter.active:continue
		var at:=place.to_local(stage.figure(fighter.uid).global_position)
		assert_lt(absf(at.x),half_width-.4,"%s hors des murs latéraux"%fighter.uid)
		assert_lt(absf(at.z),half_depth-.4,"%s hors des murs du fond"%fighter.uid)
		if fighter.is_ally():
			cameras.append(stage.turn_frame(fighter.uid,scene.battle))
			for enemy:Combatant in scene.battle.side_of(Combatant.ENEMY):
				cameras.append(stage.contact_frame(fighter.uid,enemy.uid,scene.battle))
	for index in cameras.size():
		var eye:=place.to_local(stage.to_global(cameras[index].origin))
		assert_lt(absf(eye.x),half_width-.15,"plan %d devant le mur latéral"%index)
		assert_lt(absf(eye.z),half_depth-.15,"caméra devant le mur du fond")
		for fighter: Combatant in scene.battle.fighters:
			if not fighter.active: continue
			var body := stage.figure(fighter.uid)
			var feet := place.to_local(body.global_position)
			var head := feet + Vector3.UP * float(body.get_meta("taille"))
			var closest := Geometry3D.get_closest_point_to_segment(eye, feet + Vector3.UP * .3, head)
			assert_gt(eye.distance_to(closest), .35, "plan %d hors du corps de %s" % [index, fighter.uid])
	place.free()
	HeroNames.flags=flags
