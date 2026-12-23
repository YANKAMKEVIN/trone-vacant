class_name LivingPiece
extends Node3D
## Bête modelée dans Blender en pièces articulées (`tools/blender/betes_savanes.py`), sans squelette :
## chaque partie mobile est un nœud nommé, tourné par quelques sinusoïdes. Trois allures : posée, au
## pas, en vol. Une version `_loin` d'un seul maillage la remplace au loin.

const FAR: float = 55.0

var kind: String = ""
var parts: Dictionary = {}
var _clock: float = 0.0


static func create(piece: String, seed_value: int) -> LivingPiece:
	var living := LivingPiece.new()
	living.kind = piece
	living.name = piece.capitalize()
	living._clock = float(absi(seed_value) % 997) * 0.11
	var near := (load(KitWind.model_path(piece)) as PackedScene).instantiate() as Node3D
	var far := (load(KitWind.DIR % (piece + "_loin")) as PackedScene).instantiate() as Node3D
	# Modelées face à +z, comme toutes les pièces ; une bête avance vers −z.
	near.rotation.y = PI
	far.rotation.y = PI
	near.name = "Pres"
	far.name = "Loin"
	living.add_child(near)
	living.add_child(far)
	for mesh: MeshInstance3D in near.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = KitWind.material()
		mesh.visibility_range_end = FAR
	KitWind.thrifty_shadows(near, 3 if piece == "voilier" else 1)
	for mesh: MeshInstance3D in far.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = KitWind.material()
		mesh.visibility_range_begin = FAR
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for node: Node3D in near.find_children("*", "Node3D", true, false):
		if not node is MeshInstance3D:
			living.parts[String(node.name).trim_prefix("tourne_")] = {"node": node, "rest": node.basis}
	return living


## Tourne la partie [param part] de [param turn] (radians, axes du corps) depuis son repos.
func pose(part: String, turn: Vector3) -> void:
	if parts.has(part):
		(parts[part].node as Node3D).basis = (parts[part].rest as Basis) * Basis.from_euler(turn)


## Bête à quatre pattes : [param pace] m/s ; la tête broute à l'arrêt.
func walk(delta: float, pace: float) -> void:
	_clock += delta * (1.0 + pace * 0.4)
	var swing := clampf(pace / 1.2, 0.0, 1.0) * 0.42
	var step := _clock * 5.2
	for leg: Array in [["patte_ag", 0.0], ["patte_rd", 0.5], ["patte_ad", PI], ["patte_rg", PI + 0.5]]:
		pose(leg[0], Vector3(sin(step + float(leg[1])) * swing, 0, 0))
	var grazing := smoothstep(0.35, 0.6, sin(_clock * 0.17)) * (1.0 - clampf(pace * 2.0, 0.0, 1.0))
	pose("tete", Vector3(0.95 * grazing + 0.05 * sin(step * 0.5) + 0.08 * grazing * sin(_clock * 3.0), 0.12 * sin(_clock * 0.6), 0))
	pose("queue", Vector3(0.08, 0, 0.35 * sin(_clock * 1.9) * maxf(0.0, sin(_clock * 0.43))))


## Grand oiseau : [param flap] de 0 (il plane) à 1 (il bat à plein) ; [param folded] de 0 à 1, posé.
func fly(delta: float, flap: float, folded: float) -> void:
	_clock += delta * lerpf(1.0, 1.25, flap)
	var beat := sin(_clock * 6.4)
	var late := sin(_clock * 6.4 - 0.9)
	for side: Array in [["g", -1.0], ["d", 1.0]]:
		var s: float = side[1]
		var lift := lerpf(0.10 + 0.03 * sin(_clock * 0.9), beat * 0.62, flap) * (1.0 - folded)
		pose("aile_" + side[0], Vector3(0, s * 1.25 * folded, s * (lift - 0.25 * folded)))
		pose("main_" + side[0], Vector3(0, -s * 2.35 * folded, s * lerpf(0.06, late * 0.5 - 0.1, flap) * (1.0 - folded)))
		pose("patte_" + side[0], Vector3(lerpf(1.35, 0.0, folded), 0, 0))
	pose("cou", Vector3(lerpf(-0.75, 0.10 * sin(_clock * 0.7), folded), 0.35 * sin(_clock * 0.53) * folded, 0))
	pose("queue", Vector3(0.06 * sin(_clock * 1.7) - 0.5 * folded, 0, 0))
