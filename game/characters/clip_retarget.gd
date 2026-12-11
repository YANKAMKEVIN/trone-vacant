class_name ClipRetarget
extends RefCounted
## Correction de pose entre deux squelettes Mixamo (lot A2) : la source des clips est en T
## (bras à l'horizontale), les modèles du jeu sont riggés bras le long du corps, et les axes de
## leurs os ne sont pas les mêmes. Pour chaque os, une rotation fixe O fait passer du repère de
## l'os source à celui de l'os cible une fois la cible remise dans la même pose de repos que la
## source (chaque os pivoté pour pointer vers son enfant comme dans la source). Une clé locale
## devient alors : L_cible = O(parent)⁻¹ · L_source · O(os).

const HIPS: String = "mixamorig_Hips"


## Repos de la source : os → [Transform3D] dans le repère du squelette.
static func rest_of(skeleton: Skeleton3D) -> Dictionary:
	var rest := {}
	for b in skeleton.get_bone_count():
		rest[skeleton.get_bone_name(b)] = skeleton.get_bone_global_rest(b)
	return rest


## Rotation O de chaque os de [param skeleton] présent dans [param source_rest] (os → Quaternion).
static func offsets(source_rest: Dictionary, skeleton: Skeleton3D) -> Dictionary:
	var swings := {}
	var out := {}
	for b in skeleton.get_bone_count():
		var name := skeleton.get_bone_name(b)
		if not source_rest.has(name):
			continue
		var target := skeleton.get_bone_global_rest(b).basis.get_rotation_quaternion()
		var source := (source_rest[name] as Transform3D).basis.get_rotation_quaternion()
		out[name] = source.inverse() * (_swing(source_rest, skeleton, b, swings) * target)
	return out


## Clé locale de la source [param local] pour l'os [param bone] de la cible.
static func convert(local: Quaternion, bone: String, parent: String, table: Dictionary) -> Quaternion:
	var own: Quaternion = table.get(bone, Quaternion.IDENTITY)
	var above: Quaternion = table.get(parent, Quaternion.IDENTITY)
	return (above.inverse() * local * own).normalized()


## Pivot qui oriente l'os [param b] de la cible vers son enfant comme dans la source ; l'os sans
## enfant commun (tête, bout des doigts) et les hanches reprennent celui de leur parent.
static func _swing(source_rest: Dictionary, skeleton: Skeleton3D, b: int, memo: Dictionary) -> Quaternion:
	if memo.has(b):
		return memo[b]
	var swing := Quaternion.IDENTITY
	var parent := skeleton.get_bone_parent(b)
	var name := skeleton.get_bone_name(b)
	var child := _main_child(skeleton, b, source_rest)
	if name == HIPS or child < 0:
		swing = _swing(source_rest, skeleton, parent, memo) if parent >= 0 and name != HIPS else swing
	else:
		var here := skeleton.get_bone_global_rest(b).origin
		var dt := (skeleton.get_bone_global_rest(child).origin - here).normalized()
		var src: Transform3D = source_rest[name]
		var ds := ((source_rest[skeleton.get_bone_name(child)] as Transform3D).origin - src.origin).normalized()
		if dt.length() > 0.5 and ds.length() > 0.5 and dt.dot(ds) > -0.999:
			swing = Quaternion(dt, ds)
	memo[b] = swing
	return swing


## Enfant qui donne la direction de l'os : le cou plutôt que les épaules, présent dans la source.
static func _main_child(skeleton: Skeleton3D, b: int, source_rest: Dictionary) -> int:
	var best := -1
	for c in skeleton.get_bone_children(b):
		var name := skeleton.get_bone_name(c)
		if not source_rest.has(name):
			continue
		if best < 0 or not (name.contains("Shoulder") or name.contains("UpLeg")):
			best = c
	return best
