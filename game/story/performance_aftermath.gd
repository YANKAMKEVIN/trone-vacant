extends RefCounted
## Tableaux du lieu après le récit : mêmes corps, sauvegardés par les drapeaux existants.
## L'application différée laisse les prises et expressions de la scène se libérer d'abord.
static func refresh(cast: StoryCast) -> void:
	for entry: Dictionary in cast.tableaux:
		var d := cast.director
		if not StoryScene.holds(str(entry.get("si","")),d.host.state.flags): continue
		if d.runner != null and d.runner.scene.id == str(entry.get("sauf_scene","")): continue
		var key := str(entry.get("prise",""))
		if key.is_empty() or _find(d.place,key) != null: continue
		var pending := "tableau_lieu_"+key
		if cast.has_meta(pending): continue
		cast.set_meta(pending,true)
		_play.call_deferred(weakref(cast),entry.duplicate(true))

static func _find(place: Place, key: String) -> ScenePerformance:
	for node in place.get_children():
		if node is ScenePerformance and node.id == key and not node.is_queued_for_deletion(): return node
	return null

static func _play(holder: WeakRef, entry: Dictionary) -> void:
	# Certaines poses reprennent un acteur que le récit vient de libérer en différé.
	if bool(entry.get("apres_nettoyage",false)):
		var pending_cast := holder.get_ref() as StoryCast
		if pending_cast == null or not pending_cast.is_inside_tree(): return
		await pending_cast.get_tree().process_frame
	var cast := holder.get_ref() as StoryCast
	if cast == null or not cast.is_inside_tree(): return
	var key := str(entry.prise)
	cast.remove_meta("tableau_lieu_"+key)
	var d := cast.director
	if not StoryScene.holds(str(entry.get("si","")),d.host.state.flags): return
	if d.runner != null and d.runner.scene.id == str(entry.get("sauf_scene","")): return
	if _find(d.place,key) != null: return
	ScenePerformance.play(d,key,true)
	var tree := cast.get_tree()
	for i in 3: await tree.physics_frame
	if not is_instance_valid(cast) or not cast.is_inside_tree(): return
	var take := _find(cast.director.place,key)
	if take == null or not bool(take.spec.get("collisions_corps",false)): return
	for actor: Dictionary in take.actors.values():
		var points: Dictionary = actor.pose.last_points
		if points.is_empty(): continue
		var body: Node3D = actor.body
		var bounds := AABB(body.to_local(points.values()[0]),Vector3.ZERO)
		for point: Vector3 in points.values(): bounds = bounds.expand(body.to_local(point))
		bounds = bounds.grow(.08)
		var shape := BoxShape3D.new()
		shape.size = Vector3(maxf(.25,bounds.size.x),maxf(.2,bounds.size.y),maxf(.25,bounds.size.z))
		var collider := body.get_node_or_null("Collision") as CollisionShape3D
		if collider == null: continue
		collider.set_deferred("shape",shape)
		collider.set_deferred("position",bounds.get_center())
		collider.set_meta("corps_au_sol",true)
