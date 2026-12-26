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
	return ids


## Identité narrative explicite d'un profil d'équipe ; aucun rapprochement par nom traduit.
static func _story_id(follower: Dictionary) -> String:
	var profile: Dictionary = BattleCatalog.shared().fighters.get(str(follower.id), {})
	return str(profile.get("personnage_recit", follower.id))


## Tourne tout le corps [param body] vers [param point] (le regard seul s'arrête à 55°).
static func turn(body: Dictionary, point: Vector3) -> void:
	var holder: Variant = body.get("body")
	var node: Node3D = holder if holder is Node3D else body.frame
	var way := point - node.global_position
	var yaw := atan2(-way.x, -way.z)
	if node is Player:
		(node as Player).set_facing(yaw)
	else:
		node.global_rotation.y = yaw


## Visage du corps [param body] dans le monde : l'os de la tête, ou [param volume_face] mètres
## au-dessus d'un volume neutre.
static func face_of(body: Dictionary, volume_face: float) -> Vector3:
	var skeleton: Skeleton3D = body.get("skeleton")
	if skeleton != null:
		var head := DialoguePose.bone_of(skeleton, "Head")
		if head >= 0:
			# Le haut de l'os de la tête est à la nuque : le visage est un peu plus haut.
			return skeleton.global_transform * skeleton.get_bone_global_pose(head).origin + Vector3.UP * 0.08
	var frame: Node3D = body.frame
	return frame.global_position + Vector3.UP * volume_face
