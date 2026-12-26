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
			# Deux soldats du même rôle se dirigent par leur identifiant de distribution.
			if id not in [str(m.get("who", "")), str(m.get("id", ""))] or not body.is_visible_in_tree():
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


## Une réplique peut remplacer un suiveur : un ancien corps caché ne doit pas bloquer le nouveau.
static func cached(place: Place, cast: StoryCast, bodies: Dictionary, id: String) -> Dictionary:
	if id.is_empty(): return {}
	if bodies.has(id):
		var known: Dictionary = bodies[id]
		if is_instance_valid(known.frame) and (known.frame as Node3D).is_visible_in_tree(): return known
		bodies.erase(id)
	var found := find(place, cast, id)
	if found.is_empty() or not (found.frame as Node3D).is_visible_in_tree(): return {}
	if found.get("skeleton") != null:
		found["pose"] = DialoguePose.attach(found.skeleton, found.frame)
	bodies[id] = found
	return found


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


## Volumes des autres acteurs : tête, buste et bassin. Les triangles de repos ne suivent
## pas les os animés ; un adulte ne doit pas masquer un interlocuteur plus petit.
static func clear_ray(place: Place, from: Vector3, to: Vector3, hit: Dictionary) -> Dictionary:
	var nearest := from.distance_to(hit.position) if not hit.is_empty() else from.distance_to(to)
	for id: String in visible_ids(place, place.story.cast):
		var body := find(place, place.story.cast, id)
		if body.is_empty(): continue
		var face := face_of(body, 1.48)
		if face.distance_to(from) < 0.4: continue  # Le locuteur est l’origine du rayon.
		var feet: Vector3 = (body.frame as Node3D).global_position
		var height := maxf(.8, face.y - feet.y)
		var volumes: Array[Dictionary] = [
			{"center":face, "radius":.42},
			{"center":feet.lerp(face,.58), "radius":clampf(height*.28,.24,.46)},
			{"center":feet.lerp(face,.28), "radius":clampf(height*.22,.20,.36)}]
		for volume: Dictionary in volumes:
			var points := Geometry3D.segment_intersects_sphere(from, to, volume.center, volume.radius)
			if not points.is_empty() and from.distance_to(points[0]) < nearest:
				nearest = from.distance_to(points[0])
				hit = {"position":points[0], "collider":body.frame}
	return hit


## Identité narrative explicite du profil ; aucun rapprochement par nom traduit.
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
