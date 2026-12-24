extends GutTest
## Dans la nef, les plans de combat ne filment ni l’intérieur des colonnes ni celui des braseros.

func test_throne_fights_keep_their_subjects_clear_of_columns_and_braziers() -> void:
	var flags:=HeroNames.flags
	for group_id in ["garde_akissi", "ch14_essomba_1", "ch14_essomba_2",
			"ch14_essomba_couronnement", "ch14_essomba_prix_fort", "ch14_essomba_exil"]:
		var state:=Boot.debug_state("chapitre13_region" if group_id=="garde_akissi" else "chapitre14_palais_region")
		state.place="salle_du_trone"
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
		field.engage(field.group(group_id),"normal")
		var scene:=field.battle_scene
		var stage:=scene.stage
		var solids:Array[MeshInstance3D]=[]
		for node in place.get_node("Salle").find_children("*","StaticBody3D",true,false):
			if str(node.name).begins_with("Colonne") or str(node.name).begins_with("brasero_"):
				solids.append_array(node.find_children("*","MeshInstance3D",true,false))
		assert_gt(solids.size(),8,"les obstacles réels de la nef ont été chargés")
		var plans:Array[Dictionary]=[]
		var enemies:=scene.battle.side_of(Combatant.ENEMY)
		for enemy:Combatant in enemies:
			plans.append({"camera":stage.base_frame(scene.battle),"target":enemy.uid})
		for ally:Combatant in scene.battle.side_of(Combatant.ALLY):
			for enemy:Combatant in enemies:
				plans.append({"camera":stage.turn_frame(ally.uid,scene.battle),"target":enemy.uid})
				plans.append({"camera":stage.contact_frame(ally.uid,enemy.uid,scene.battle),"target":ally.uid})
		var blocked:=0
		var triangles:Dictionary={}
		for plan:Dictionary in plans:
			var target:=stage.figure(str(plan.target))
			var from:Vector3=stage.to_global((plan.camera as Transform3D).origin)
			var to:=target.global_position+Vector3.UP*float(target.get_meta("taille"))*.9
			for mesh:MeshInstance3D in solids:
				var inverse:=mesh.global_transform.affine_inverse()
				var begin:=inverse*from
				var end:=inverse*to
				if mesh.get_aabb().intersects_segment(begin,end)==null:continue
				if not triangles.has(mesh.mesh):triangles[mesh.mesh]=mesh.mesh.generate_triangle_mesh()
				var faces:TriangleMesh=triangles[mesh.mesh]
				if faces!=null and not faces.intersect_segment(begin,end).is_empty():
					blocked+=1
		assert_eq(blocked,0,"%s : sujets dégagés des colonnes et des vasques"%group_id)
		place.free()
	HeroNames.flags=flags
