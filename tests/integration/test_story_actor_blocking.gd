extends GutTest
## Les interlocuteurs se tournent vers le héros ou leur partenaire, hors de son point d’arrivée.

func test_new_dialogue_actors_face_their_partner_and_leave_the_arrival_clear() -> void:
	var flags := HeroNames.flags
	for row: Dictionary in [
		{"place":"fleuve_region", "scene":"ch9_09_aveu", "anchor":[63,28.4], "who":["etonde","ndjock","pecheur"]},
		{"place":"salines", "scene":"ch9_09_aveu", "anchor":[0,18.4], "who":["etonde","ndjock","pecheur"]},
		{"place":"fleuve_region", "scene":"ch9_10_assaut", "anchor":[85.4,16], "who":["pecheur"]},
		{"place":"peage_pointe", "scene":"ch9_10_assaut", "anchor":[0,26], "who":["pecheur"]},
		{"place":"gue_region", "scene":"ch12_fin", "anchor":[92,-82], "who":["messager"]},
		{"place":"camp_aube", "scene":"ch12_fin", "anchor":[0,4.5], "who":["messager"]},
		{"place":"chambre_aya", "scene":"ch12_aya_02_chambre", "anchor":[0,2.6], "who":["mere_aya","sika"]}]:
		var state := GameState.new()
		state.place = str(row.place)
		state.flags = {"chapitre1.fini":true, "ch9.etape":"aveu", "ch12.etape":"rallier"}
		if row.scene == "ch9_10_assaut": state.flags["ch9.etape"] = "peage"
		state.position = Vector3(float(row.anchor[0]), 0, float(row.anchor[1]))
		for trigger:Dictionary in StoryCatalog.triggers(state.place):
			if trigger.get("arrivee",false): state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
		ChapterCards.mark_seen(state.flags)
		var place := Place.create(state)
		add_child_autofree(place)
		place.story.set_process(false)
		place.story.set_physics_process(false)
		place.player.set_physics_process(false)
		await wait_physics_frames(3)
		place.story.runner = StoryRunner.new(place.story.catalog.scene(str(row.scene)), state.flags)
		place.story.cast.refresh()
		for who:String in row.who:
			var member:Dictionary = place.story.cast.members.filter(func(m:Dictionary)->bool:
				return m.who==who and m.body.visible)[0]
			var body:Node3D = member.body
			var target := place.player.global_position
			if row.place == "chambre_aya":
				var other := "sika" if who=="mere_aya" else "mere_aya"
				target = (place.story.cast.members.filter(func(m:Dictionary)->bool:
					return m.who==other and m.body.visible)[0].body as Node3D).global_position
			var direction := target-body.global_position
			direction.y=0
			assert_gt(direction.length(), .8, "%s/%s : les corps ne se superposent pas"%[row.place,who])
			assert_gt((-body.global_basis.z).dot(direction.normalized()), .7,
				"%s/%s regarde son interlocuteur"%[row.place,who])
		place.free()
	HeroNames.flags=flags
