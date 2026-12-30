extends RefCounted
## Repère d'un contact ou d'un regard : point du lieu, ou os d'un vrai corps.

static func make(place: Place, data: Dictionary) -> Dictionary:
	var result := {"rotation_max_deg":clampf(float(data.get("rotation_max_deg",38.0)),0.0,38.0),
		"coude_serre":bool(data.get("coude_serre",false)),
		"doigts_etendus":bool(data.get("doigts_etendus",false)),
		"direction_doigts":_vector(data.get("direction_doigts",[])),
		"pole_coude":_vector(data.get("pole_coude",[])),
		"normale":_vector(data.get("normale",[0,1,0])), "paume_sol":bool(data.get("paume_sol",false)),
		"paume_surface":bool(data.get("paume_surface",false))}
	result["doigts"]={}
	for finger: String in data.get("doigts",{}):result.doigts[finger]=make(place,data.doigts[finger])
	if data.has("objet"):
		for node:Node in place.get_children():
			if not node is ScenePerformance or not node.objects.has(str(data.objet)):continue
			var item:=node.objects[str(data.objet)].get("node") as Node3D
			if not is_instance_valid(item):continue
			result.node=item.find_child(str(data.get("repere_objet","Prise")),true,false)
			result.decalage=_vector(data.get("decalage",[0,0,0]))
			return result
		return result
	if data.has("point"):
		var p: Array = data.point
		result.point = place.to_global(Vector3(p[0],place.layout.ground_y(p[0],p[2])+float(p[1]),p[2]))
		return result
	var body := StagingCast.find(place,place.story.cast,str(data.get("acteur","")))
	result.merge({"skeleton":body.get("skeleton"), "os":str(data.get("os","Head")),
		"repere":str(data.get("repere","monde")), "decalage":_vector(data.get("decalage",[0,0,0])),
		"paume":bool(data.get("paume",false)), "paume_surface":bool(data.get("paume_surface",false)),
		"doigts_paralleles":bool(data.get("doigts_paralleles",false)),
		"vers":str(data.get("vers","")), "part":float(data.get("part",.5))})
	return result


static func _vector(values: Array) -> Vector3:
	return Vector3(values[0],values[1],values[2]) if values.size()==3 else Vector3.INF
