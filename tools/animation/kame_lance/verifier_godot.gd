extends SceneTree
## Relit le GLB livré dans Godot (GLTFDocument, comme à l'import) et mesure chaque image :
## lance posée comme BattleEquipment (os RightHand, rotation_deg, position, taille / 1,70),
## main gauche sur le manche, pointe et fer, pieds, squelette identique à kame.glb.
## godot --headless --path . -s tools/animation/kame_lance/verifier_godot.gd -- <glb> <sortie.json>

const ORIGINAL := "res://assets/personnages/kame/kame.glb"
const TAILLE := 1.35
# Prises (repère de l'os de la main, identique dans Blender et Godot) : prises.json ; chaque geste
# nomme la sienne dans gestes.json (« creux » par défaut).
const PRISES := "res://tools/animation/kame_lance/prises.json"
const GESTES := "res://tools/animation/kame_lance/gestes.json"


func _initialize() -> void:
	_lancer.call_deferred()


func _lancer() -> void:
	var args := OS.get_cmdline_user_args()
	var livre := _charger(args[0])
	var origine := _charger(ProjectSettings.globalize_path(ORIGINAL))
	root.add_child(livre)
	root.add_child(origine)
	var rapport := {"squelette": _comparer(_squelette(origine), _squelette(livre))}
	var lance: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/personnages/armes_combat.json")).armes.lance
	var prises: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PRISES))
	var gestes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GESTES)).gestes
	var attaches := {}
	for mode: String in prises:
		if not mode.begins_with("_"):
			var t := _attache(prises[mode])
			attaches[mode] = {"rotation_deg": _arrondi(t.basis.get_euler(EULER_ORDER_YXZ) * 180.0 / PI),
				"position": _arrondi(t.origin)}
	rapport["prises"] = attaches
	var player := _trouver(livre, "AnimationPlayer") as AnimationPlayer
	var skel := _squelette(livre)
	var anims := {}
	for nom in player.get_animation_list():
		var mode := str(gestes.get(String(nom), {}).get("prise", "creux"))
		anims[nom] = _mesurer(player, skel, String(nom), lance, prises[mode])
		anims[nom]["prise"] = mode
	rapport["animations"] = anims
	var f := FileAccess.open(args[1], FileAccess.WRITE)
	f.store_string(JSON.stringify(rapport, "\t"))
	print("VERIF ", args[1])
	quit()


func _charger(chemin: String) -> Node:
	var doc := GLTFDocument.new()
	var etat := GLTFState.new()
	var err := doc.append_from_file(chemin, etat)
	assert(err == OK, "lecture impossible : " + chemin)
	return doc.generate_scene(etat)


## Attache de la maille dans le repère de l'os RightHand (sans l'échelle, appliquée par le jeu) :
## +Y de la maille vers la pointe, X = doigts rendus perpendiculaires au manche.
func _attache(p: Dictionary) -> Transform3D:
	var y := Vector3(p.pointe[0], p.pointe[1], p.pointe[2]).normalized()
	var doigts := Vector3(0, 1, 0)
	var x := (doigts - y * doigts.dot(y)).normalized()
	var centre := Vector3(p.centre[0], p.centre[1], p.centre[2])
	return Transform3D(Basis(x, y, x.cross(y)), centre + y * float(p.get("recul", 0.0)))


func _mesurer(player: AnimationPlayer, skel: Skeleton3D, nom: String, lance: Dictionary,
		spec_prise: Dictionary) -> Dictionary:
	var attache := _attache(spec_prise)
	var c: Array = spec_prise.centre
	var prise_g := Vector3(-float(c[0]), float(c[1]), float(c[2]))
	var anim := player.get_animation(nom)
	var pistes := {}
	for i in anim.get_track_count():
		var t := anim.track_get_type(i)
		pistes[t] = int(pistes.get(t, 0)) + 1
	var echelle := TAILLE / 1.7
	var longueur := float(lance.longueur) * echelle
	var lame := float(lance.lame) * echelle
	var images := []
	var n := int(round(anim.length * 60.0))
	player.play(nom)
	for f in n + 1:
		player.seek(f / 60.0, true)
		var main_d := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("mixamorig_RightHand"))
		var main_g := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("mixamorig_LeftHand"))
		var maille := main_d * attache
		var axe := maille.basis.y.normalized()
		var g := main_g * prise_g
		var le_long := (g - maille.origin).dot(axe)
		var ecart := ((g - maille.origin) - axe * le_long).length()
		var img := {"t": snappedf(f / 60.0, 0.0001), "ecart_main_g": snappedf(ecart, 0.0001),
			"main_g_le_long": snappedf(le_long, 0.0001),
			"pointe": _arrondi(maille.origin + axe * (longueur * 0.65 + lame)),
			"fer": _arrondi(maille.origin + axe * (longueur * 0.65 + lame * 0.5))}
		for cote in ["Left", "Right"]:
			for os_nom in ["ToeBase", "Foot"]:
				var p := skel.global_transform * skel.get_bone_global_pose(
					skel.find_bone("mixamorig_" + cote + os_nom))
				img[cote + os_nom] = _arrondi(p.origin)
		images.append(img)
	return {"duree": anim.length, "boucle": anim.loop_mode != Animation.LOOP_NONE,
		"pistes": pistes, "racine_animee": _racine_animee(anim), "images": images}


func _racine_animee(anim: Animation) -> bool:
	for i in anim.get_track_count():
		var chemin := String(anim.track_get_path(i))
		if not chemin.contains(":"):
			return true
		if chemin.ends_with(":mixamorig_Hips") and anim.track_get_type(i) == Animation.TYPE_ROTATION_3D:
			continue
	return false


func _comparer(a: Skeleton3D, b: Skeleton3D) -> Dictionary:
	var ecarts := []
	for i in a.get_bone_count():
		var nom := a.get_bone_name(i)
		var j := b.find_bone(nom)
		if j < 0:
			ecarts.append("absent : " + nom)
			continue
		var ra := a.get_bone_rest(i)
		var rb := b.get_bone_rest(j)
		var d := 0.0
		for k in 3:
			d = maxf(d, (ra.basis[k] - rb.basis[k]).length())
		if ra.origin.distance_to(rb.origin) > 1e-4 or d > 1e-4:
			ecarts.append("repos différent : " + nom)
		var pa := a.get_bone_parent(i)
		var pb := b.get_bone_parent(j)
		if (pa < 0) != (pb < 0) or (pa >= 0 and a.get_bone_name(pa) != b.get_bone_name(pb)):
			ecarts.append("parent différent : " + nom)
	return {"os": a.get_bone_count(), "os_livres": b.get_bone_count(), "ecarts": ecarts,
		"chemin": String(a.get_path()).get_slice("/", 3) + " / " + String(b.get_path()).get_slice("/", 3)}


func _squelette(n: Node) -> Skeleton3D:
	return _trouver(n, "Skeleton3D") as Skeleton3D


func _trouver(n: Node, classe: String) -> Node:
	if n.is_class(classe):
		return n
	for c in n.get_children():
		var r := _trouver(c, classe)
		if r:
			return r
	return null


func _arrondi(v: Vector3) -> Array:
	return [snappedf(v.x, 0.0001), snappedf(v.y, 0.0001), snappedf(v.z, 0.0001)]
