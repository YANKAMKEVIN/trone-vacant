class_name BattleEquipment
extends RefCounted
## Armes réellement liées aux mains du squelette ; aucune figure humaine de remplacement.


static func equip(figure: Node3D, weapon: String, profile_id: String = "",
		offhand: String = "", two_handed: bool = false) -> void:
	if not profile_id.is_empty():
		figure.set_meta("profil_combat", profile_id)
	else:
		profile_id = String(figure.get_meta("profil_combat", ""))
	if weapon.is_empty():
		weapon = String(ArmamentMesh.data().porteurs.get(profile_id, ""))
	if offhand.is_empty() and profile_id in ArmamentMesh.data().get("boucliers", []):
		offhand = "bouclier"
	if offhand == weapon:
		offhand = ""
	if two_handed:
		offhand = ""
	if String(figure.get_meta("arme_combat", "")) == weapon \
			and String(figure.get_meta("arme_secondaire", "")) == offhand:
		return
	for old in figure.get_meta("prises_combat", []):
		if is_instance_valid(old):
			(old as Node).get_parent().remove_child(old)
			(old as Node).free()
	if figure.has_meta("corde_combat"):
		var old_cord := figure.get_meta("corde_combat") as BowCord
		if is_instance_valid(old_cord):
			old_cord.free()
		figure.remove_meta("corde_combat")
	figure.set_meta("prises_combat", [])
	figure.set_meta("arme_combat", weapon)
	figure.set_meta("arme_secondaire", offhand)
	var skeleton := skeleton_of(figure)
	if skeleton == null:
		return
	var body := body_of(figure)
	WeaponGrip.close(skeleton, body, [])
	var spec: Dictionary = ArmamentMesh.data().armes.get(weapon, {})
	if spec.is_empty():
		return
	var holds: Array[Dictionary] = [{"arme": weapon, "main": spec.get("main", "RightHand")}]
	if bool(spec.get("double", false)):
		holds.append({"arme": weapon, "main": "LeftHand"})
	if ArmamentMesh.data().armes.has(offhand):
		holds.append({"arme": offhand, "main": "LeftHand"})
	var sockets: Array[Node3D] = []
	var hands: Array[String] = []
	for hold in holds:
		var side := String(hold.main)
		var item := String(hold.arme)
		var shape: Dictionary = ArmamentMesh.data().armes[item]
		var bone := "mixamorig_" + side
		if skeleton.find_bone(bone) < 0:
			bone = "mixamorig:" + side
		if skeleton.find_bone(bone) < 0:
			continue
		var socket := BoneAttachment3D.new()
		socket.name = "Prise_" + side
		socket.bone_name = bone
		skeleton.add_child(socket)
		var mesh := MeshInstance3D.new()
		mesh.name = "Arme_" + item
		mesh.mesh = ArmamentMesh.mesh_for(item)
		mesh.layers = 3
		var axis: Array = shape.rotation_deg
		mesh.rotation_degrees = Vector3(float(axis[0]), float(axis[1]), float(axis[2]))
		mesh.position = WeaponGrip.offset_of(body, shape.position)
		var size := float(figure.get_meta("taille", 1.7)) / 1.7
		mesh.scale = Vector3.ONE * size / skeleton.global_basis.get_scale().abs()
		socket.add_child(mesh)
		sockets.append(socket)
		hands.append(side)
		if item == "arc":
			var cord := BowCord.new()
			cord.bow = mesh
			cord.skeleton = skeleton
			cord.hand = skeleton.find_bone("mixamorig_RightHand")
			cord.length_m = float(shape.longueur)
			figure.add_child(cord)
			figure.set_meta("corde_combat", cord)
	figure.set_meta("prises_combat", sockets)
	WeaponGrip.close(skeleton, body, hands)


static func update(figure: Node3D, usage: String) -> void:
	if BattleMotions.is_motion(usage):
		show_held(figure, true)
		var spec := BattleMotions.recipe(usage)
		var weapon := String(spec.get("arme_visuelle", usage.get_slice(":", 2)))
		var offhand := String(spec.get("arme_secondaire", ""))
		if not weapon.is_empty() or not offhand.is_empty():
			equip(figure, weapon, "", offhand, spec.has("prise_lance"))
		if figure.has_meta("corde_combat") and spec.get("arme_visuelle", "") == "arc":
			(figure.get_meta("corde_combat") as BowCord).draw()

	AuthoredCombat3D.equipment(figure, usage)


static func skeleton_of(figure: Node3D) -> Skeleton3D:
	for child in figure.get_children():
		if child is KameModel:
			return (child as KameModel).skeleton
		if child is CharacterModel:
			var body := child as CharacterModel
			if String(body.entry.get("squelette", "mixamo")) == "mixamo":
				return body.skeleton
	return null


## Corps porté par [param figure] (clé de `modeles.json`), ou "".
static func body_of(figure: Node3D) -> String:
	for child in figure.get_children():
		if child is CharacterModel:
			return (child as CharacterModel).id
	return ""


static func show_held(figure: Node3D, visible_: bool) -> void:
	if figure == null:
		return
	for socket in figure.get_meta("prises_combat", []):
		if is_instance_valid(socket):
			(socket as Node3D).visible = visible_


static func release(figure: Node3D, path: String) -> void:
	if figure == null:
		return
	if path == "harpon":
		show_held(figure, false)
	if path == "fleche" and figure.has_meta("corde_combat"):
		(figure.get_meta("corde_combat") as BowCord).release()
