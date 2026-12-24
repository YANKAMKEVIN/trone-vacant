class_name StagingCast
extends RefCounted
## Retrouve dans un lieu 3D le corps de qui parle, pour [DialogueStaging] : le héros joué, un
## compagnon qui le suit ([PartyFollowers]) ou un personnage posé par le récit ([StoryCast]).
## Un corps : {"frame": nœud tourné vers son regard, "skeleton": Skeleton3D ou null,
## "model": CharacterModel ou null, "body": nœud physique ou null}.


## Corps de [param id] visible dans [param place], ou {}.
static func find(place: Place, cast: StoryCast, id: String) -> Dictionary:
	if place.player != null and place.player.model != null and id == place.player.hero:
		var kame := place.player.model
		return {"frame": kame, "skeleton": kame.skeleton, "model": null, "body": place.player}
	if place.followers != null:
		for f: Dictionary in place.followers.followers:
			var shown := (f.body as Node3D).is_visible_in_tree()
			if shown and id in [str(f.id), str(f.figure), _story_id(f)]:
				var model: CharacterModel = f.model
				return {"frame": model, "skeleton": model.skeleton, "model": null, "body": null}
	if cast != null:
		for m: Dictionary in cast.members:
			var body: Node3D = m.body
			if str(m.get("who", "")) != id or not body.is_visible_in_tree():
				continue
			for child in body.get_children():
				if child is CharacterModel:
					var model := child as CharacterModel
					return {"frame": model, "skeleton": model.skeleton, "model": model, "body": body}
			return {"frame": body, "skeleton": null, "model": null, "body": body}
	# Une sentinelle déjà posée par la rencontre peut parler avant le combat.
	# Utiliser ce corps réel évite de filmer Kamé à sa place ou de créer un double.
	var field := place.get_node_or_null("Rencontres") as EncounterField
	if field != null:
		for group: Dictionary in field.guards:
			for figure: Node3D in group.figures:
				if not figure.is_visible_in_tree() or str(figure.get_meta("combattant", "")) != id:
					continue
				for child in figure.get_children():
					if child is CharacterModel:
						return {"frame": child, "skeleton": child.skeleton, "model": child, "body": null}
	return {}


## Identifiants des corps visibles (héros, compagnons, personnages posés).
static func visible_ids(place: Place, cast: StoryCast) -> Array[String]:
	var ids: Array[String] = []
	if place.player != null:
		ids.append(place.player.hero)
	if place.followers != null:
		for f: Dictionary in place.followers.followers:
			if (f.body as Node3D).is_visible_in_tree():
				ids.append(_story_id(f))
	if cast != null:
		for m: Dictionary in cast.members:
			if (m.body as Node3D).is_visible_in_tree() and not ids.has(str(m.get("who", ""))):
				ids.append(str(m.get("who", "")))
	var field := place.get_node_or_null("Rencontres") as EncounterField
	if field != null:
		for group: Dictionary in field.guards:
			for figure: Node3D in group.figures:
				var id := str(figure.get_meta("combattant", ""))
				if figure.is_visible_in_tree() and not id.is_empty() and not ids.has(id):
					ids.append(id)
	return ids


## Identité narrative explicite d'un profil d'équipe ; aucun rapprochement par nom traduit.
static func _story_id(follower: Dictionary) -> String:
	var profile: Dictionary = BattleCatalog.shared().fighters.get(str(follower.id), {})
	return str(profile.get("personnage_recit", follower.id))


## Visage du corps [param body] dans le monde : l'os de la tête, ou [param volume_face] mètres
## au-dessus d'un volume neutre.
static func face_of(body: Dictionary, volume_face: float) -> Vector3:
	var skeleton: Skeleton3D = body.get("skeleton")
	if skeleton != null:
		var performance := skeleton.get_node_or_null("JeuCorps") as PerformancePose
		if performance != null and performance.last_face != Vector3.INF:
			return performance.last_face
		var head := DialoguePose.bone_of(skeleton, "Head")
		if head >= 0:
			# Le haut de l'os de la tête est à la nuque : le visage est un peu plus haut.
			return skeleton.global_transform * skeleton.get_bone_global_pose(head).origin + Vector3.UP * 0.08
	var frame: Node3D = body.frame
	return frame.global_position + Vector3.UP * volume_face
