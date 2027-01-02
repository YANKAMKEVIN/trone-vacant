extends "res://game/deux_d/bot_2d.gd"
## Même validation et sauvegarde ; seule la fermeture QA est différée.
func _succeed() -> void:
	done = true
	boot.place.hero.forced_input = Vector2.ZERO
	if (route.get("reste", []) as Array).is_empty():
		var ending: Array[String] = []
		for key: String in ["fin.issue", "jeu.fin", "ch14.essomba", "ch14.couloir_perdu", "fin.etre_cher"]:
			if Saves.state.flags.has(key):
				ending.append("%s=%s" % [key, Saves.state.flags[key]])
		if not ending.is_empty():
			print("BOT FIN : %s" % ", ".join(ending))
	var missing: Array[String] = []
	for flag: String in route.get("attendus", []):
		# Valeur posée par le départ de debug : dans une chaîne, elle vient du jeu joué, pas du départ.
		if chained and (flag in route.get("hors_chaine", []) or (not full_chain and flag in route.get("hors_tranche", []))):
			continue
		if not StoryScene.holds(flag, Saves.state.flags):
			missing.append(flag)
	if not missing.is_empty():
		_fail("drapeaux attendus absents : %s" % ", ".join(missing))
		return
	var expected := Saves.state.place
	Saves.save_now()
	var at := boot.place.hero.meters()
	var reread := GameState.from_dict(SaveSystem.new(Saves.slot_path(Saves.slot)).read())
	var gap := Vector2(reread.position.x, reread.position.z).distance_to(at)
	if reread.place != expected or gap > POSITION_TOLERANCE:
		_fail("sauvegarde relue différente (%s, écart %.3f m)" % [reread.place, gap])
		return
	var rest: Array = route.get("reste", [])
	if not rest.is_empty():
		_next_route(rest)
		return
	print("BOT RÉUSSI : %s en %.1f s ; %d sauvegardes relues ; vu %d fois ; lieux : %s ; scènes : %s" % [route.get("but", ""),
		elapsed, saves_checked, times_caught, ", ".join(places_seen), ", ".join(scenes_played)])
	get_tree().root.get_node("QACleaner").finish.call_deferred(boot)


## Étape suivante d'une chaîne : le parcours change, la partie continue (état, sauvegarde, lieu).
