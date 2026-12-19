extends SceneTree
## Relit le GLB candidat dans Godot (GLTFDocument, comme à l'import) : noms, durées, pistes,
## squelette contre kame.glb, raccord avec l'image 0 de l'attaque (kame_lance.glb), paumes
## contre l'axe du manche RÉELLEMENT équipé (attache BoneAttachment3D sur RightHand) à chaque
## image et à chaque demi-image (interpolation), repère Y haut / avant +Z, racine et bassin.
## godot --headless --audio-driver Dummy --path <projet> -s verifier_godot.gd -- \
##     <candidat.glb> <kame.glb> <kame_lance.glb> <prises.json> <gardes.json> <sortie.json>

const TAILLE := 1.35
const MAINS := {"D": "mixamorig_RightHand", "G": "mixamorig_LeftHand"}


func _initialize() -> void:
	_lancer.call_deferred()


func _lancer() -> void:
	var a := OS.get_cmdline_user_args()
	var cand := _charger(a[0])
	var orig := _charger(a[1])
	var att := _charger(a[2])
	for n in [cand, orig, att]:
		root.add_child(n)
	var prises: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[3]))
	var gardes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[4]))
	var rapport := {"godot": Engine.get_version_info().string,
		"squelette": _comparer(_trouver(orig, "Skeleton3D"), _trouver(cand, "Skeleton3D")),
		"attaches": {}, "clips": {}}
	for mode in ["poing", "creux"]:
		var t := _attache(prises[mode])
		rapport.attaches[mode] = {"position": _arr(t.origin),
			"rotation_deg_yxz": _arr(t.basis.get_euler(EULER_ORDER_YXZ) * 180.0 / PI)}
	var pc := _trouver(cand, "AnimationPlayer") as AnimationPlayer
	var pa := _trouver(att, "AnimationPlayer") as AnimationPlayer
	var sc := _trouver(cand, "Skeleton3D") as Skeleton3D
	var sa := _trouver(att, "Skeleton3D") as Skeleton3D
	rapport["animations_presentes"] = Array(pc.get_animation_list())
	for nom: String in gardes.clips:
		var clip: Dictionary = gardes.clips[nom]
		if not pc.has_animation(nom):
			rapport.clips[nom] = {"absent": true}
			continue
		var ref := _pose(pa, sa, clip.source, 0.0)
		rapport.clips[nom] = _mesurer(pc, sc, nom, clip, prises[clip.prise], ref)
	var f := FileAccess.open(a[5], FileAccess.WRITE)
	f.store_string(JSON.stringify(rapport, "\t"))
	print("VERIF ", a[5])
	quit()


func _mesurer(p: AnimationPlayer, s: Skeleton3D, nom: String, clip: Dictionary, prise: Dictionary,
		ref: Dictionary) -> Dictionary:
	var anim := p.get_animation(nom)
	var types := {}
	var echelle := 0
	var hors_os := 0
	for i in anim.get_track_count():
		var t := anim.track_get_type(i)
		types[str(t)] = int(types.get(str(t), 0)) + 1
		if t == Animation.TYPE_SCALE_3D:
			echelle += 1
		if not String(anim.track_get_path(i)).contains(":"):
			hors_os += 1
	var att := _attache(prise)
	var c: Array = prise.centre
	var paume := {"D": Vector3(c[0], c[1], c[2]), "G": Vector3(-float(c[0]), c[1], c[2])}
	var n := int(round(anim.length * 60.0))
	var pire := {"D": [0.0, 0.0], "G": [0.0, 0.0]}
	var pointe := []
	var hanches := []
	for k in 2 * n + 1:  # images entières et demi-images (interpolation du moteur)
		var t := k / 120.0
		_poser(p, nom, t)
		var md := s.global_transform * s.get_bone_global_pose(s.find_bone(MAINS.D))
		var maille := md * att
		var axe := maille.basis.y.normalized()
		for cote in ["D", "G"]:
			var m := s.global_transform * s.get_bone_global_pose(s.find_bone(MAINS[cote]))
			var q: Vector3 = m * paume[cote] - maille.origin
			var e := (q - axe * q.dot(axe)).length()
			if e > pire[cote][0]:
				pire[cote] = [e, t]
		if k % 2 == 0:
			var L := float(1.85) * TAILLE / 1.7
			pointe.append(maille.origin + axe * (L * 0.65 + 0.32 * TAILLE / 1.7))
			hanches.append((s.global_transform * s.get_bone_global_pose(s.find_bone("mixamorig_Hips"))).origin)
	var res := {"duree_s": anim.length, "images": n + 1, "boucle_gltf": anim.loop_mode,
		"pistes_par_type": types, "pistes_echelle": echelle, "pistes_hors_squelette": hors_os,
		"paume_axe_max_m": {"D": snappedf(pire.D[0], 1e-6), "t_D": pire.D[1],
			"G": snappedf(pire.G[0], 1e-6), "t_G": pire.G[1]},
		"pointe_t0": _arr(pointe[0]), "avant_plus_z": pointe[0].z > 0.5,
		"hanches_deplacement_net_xz_m": snappedf(Vector2(hanches[-1].x - hanches[0].x,
			hanches[-1].z - hanches[0].z).length(), 1e-6)}
	var ex := [INF, -INF, INF, -INF, INF, -INF]
	for h: Vector3 in hanches:
		ex = [minf(ex[0], h.x), maxf(ex[1], h.x), minf(ex[2], h.y), maxf(ex[3], h.y), minf(ex[4], h.z), maxf(ex[5], h.z)]
	res["hanches_excursion_m"] = {"x": snappedf(ex[1] - ex[0], 1e-5), "y_haut": snappedf(ex[3] - ex[2], 1e-5),
		"z_avant": snappedf(ex[5] - ex[4], 1e-5)}
	res["raccord_attaque"] = {"premiere": _ecart(ref, _pose(p, s, nom, 0.0)),
		"derniere": _ecart(ref, _pose(p, s, nom, anim.length))}
	res["boucle"] = _ecart(_pose(p, s, nom, 0.0), _pose(p, s, nom, anim.length))
	return res


func _poser(p: AnimationPlayer, nom: String, t: float) -> void:
	if p.current_animation != nom:
		p.play(nom)
	p.seek(t, true)


func _pose(p: AnimationPlayer, s: Skeleton3D, nom: String, t: float) -> Dictionary:
	_poser(p, nom, t)
	var r := {}
	for i in s.get_bone_count():
		r[s.get_bone_name(i)] = s.get_bone_global_pose(i)
	return r


func _ecart(a: Dictionary, b: Dictionary) -> Dictionary:
	var dp := 0.0
	var da := 0.0
	var pire := ""
	for k in a:
		var ta: Transform3D = a[k]
		var tb: Transform3D = b[k]
		dp = maxf(dp, ta.origin.distance_to(tb.origin))
		# 2·atan2(|xyz|, |w|) : précis aux petits angles (acos du produit scalaire ne l'est pas en float32)
		var dq := ta.basis.get_rotation_quaternion().inverse() * tb.basis.get_rotation_quaternion()
		var ang := rad_to_deg(2.0 * atan2(Vector3(dq.x, dq.y, dq.z).length(), absf(dq.w)))
		if ang > da:
			da = ang
			pire = k
	return {"position_m": snappedf(dp, 1e-6), "angle_deg": snappedf(da, 1e-4), "os_pire": pire}


func _attache(p: Dictionary) -> Transform3D:
	var y := Vector3(p.pointe[0], p.pointe[1], p.pointe[2]).normalized()
	var x := (Vector3.UP - y * Vector3.UP.dot(y)).normalized()
	var centre := Vector3(p.centre[0], p.centre[1], p.centre[2])
	return Transform3D(Basis(x, y, x.cross(y)), centre + y * float(p.get("recul", 0.0)))


func _charger(chemin: String) -> Node:
	var doc := GLTFDocument.new()
	var etat := GLTFState.new()
	assert(doc.append_from_file(chemin, etat) == OK, chemin)
	return doc.generate_scene(etat)


func _comparer(a: Skeleton3D, b: Skeleton3D) -> Dictionary:
	var ecarts := []
	for i in a.get_bone_count():
		var j := b.find_bone(a.get_bone_name(i))
		if j < 0:
			ecarts.append("absent : " + a.get_bone_name(i))
			continue
		var ra := a.get_bone_rest(i)
		var rb := b.get_bone_rest(j)
		var d := 0.0
		for c in 3:
			d = maxf(d, (ra.basis[c] - rb.basis[c]).length())
		if ra.origin.distance_to(rb.origin) > 1e-4 or d > 1e-4:
			ecarts.append("repos : " + a.get_bone_name(i))
		var pa := a.get_bone_parent(i)
		var pb := b.get_bone_parent(j)
		if (pa < 0) != (pb < 0) or (pa >= 0 and a.get_bone_name(pa) != b.get_bone_name(pb)):
			ecarts.append("parent : " + a.get_bone_name(i))
	var noms := []
	for i in b.get_bone_count():
		noms.append(b.get_bone_name(i))
	return {"os_jeu": a.get_bone_count(), "os_candidat": b.get_bone_count(), "ecarts": ecarts, "noms": noms}


func _trouver(n: Node, classe: String) -> Node:
	if n.is_class(classe):
		return n
	for c in n.get_children():
		var r := _trouver(c, classe)
		if r:
			return r
	return null


func _arr(v: Vector3) -> Array:
	return [snappedf(v.x, 1e-4), snappedf(v.y, 1e-4), snappedf(v.z, 1e-4)]
