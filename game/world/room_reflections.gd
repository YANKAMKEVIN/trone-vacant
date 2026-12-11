class_name RoomReflections
extends RefCounted
## Reflets locaux d'une salle (ReflectionProbe) : l'or du trône, le métal et les sols cirés
## reflètent la salle elle-même (torches, colonnes, tentures) au lieu de la couleur unie de
## l'ambiance. La sonde est rendue une seule fois à l'arrivée (`UPDATE_ONCE`), puis lue comme
## une texture : presque rien à calculer en jeu. Piste 3 de docs/tech/budget-s21.md ; détail
## dans docs/tech/lumiere.md, « Reflets locaux ».
##
## Par défaut, chaque salle intérieure qui a sa lumière cuite (`lumiere_cuite`) reçoit une sonde
## qui couvre toute la salle, projetée en boîte (le reflet suit les murs). La section `reflets`
## du lieu la règle (`centre`, `taille`, `origine`, `intensite`) ou l'écarte (`false`).
## Le niveau de graphismes la masque (`reflets` de data/graphics/tiers.json) : une sonde masquée
## n'est jamais rendue.

## Nom du nœud de la sonde, frère de la salle.
const NODE_NAME: String = "Reflets"
## Groupe des sondes, que [method Graphics.apply_to_scene] montre ou masque selon le niveau.
const GROUP: String = "reflets_locaux"
## Hauteur du point de vue de la sonde [D] : celle d'un regard d'adulte, pour que le reflet au
## sol tombe à peu près où l'œil l'attend.
const EYE_HEIGHT: float = 1.6
## Marge autour de la salle [D] : la boîte déborde un peu des murs, sans quoi le bord des murs
## sort de la projection.
const MARGIN: float = 0.2


## Réglages de la sonde du lieu ({} sans sonde) : `centre` (Vector3), `taille` (Vector3),
## `origine` (décalage du point de vue, Vector3), `intensite` (float).
static func spec(layout: RoomLayout, outdoor: bool) -> Dictionary:
	var section: Variant = layout.data.get("reflets", null)
	if section is bool and not section:
		return {}
	if outdoor or layout.trail != null:
		return {}
	if section == null and not layout.data.has("lumiere_cuite"):
		return {}
	var given: Dictionary = section if section is Dictionary else {}
	var size := layout.size + Vector3.ONE * MARGIN * 2.0
	var center := Vector3(0.0, layout.size.y / 2.0, 0.0)
	var result := {
		"centre": _vector(given.get("centre", null), center),
		"taille": _vector(given.get("taille", null), size),
		"intensite": float(given.get("intensite", 1.0)),
	}
	# Point de vue à hauteur d'œil, au centre de la salle (décalage depuis le centre de la boîte).
	var eye := Vector3(0.0, EYE_HEIGHT - result.centre.y, 0.0)
	result["origine"] = _vector(given.get("origine", null), eye)
	return result


## Pose la sonde du lieu sous [param place] ; rend le nœud, ou null si le lieu n'en a pas.
static func attach(layout: RoomLayout, place: Node3D, outdoor: bool) -> ReflectionProbe:
	var s := spec(layout, outdoor)
	if s.is_empty():
		return null
	var probe := ReflectionProbe.new()
	probe.name = NODE_NAME
	probe.position = s.centre
	probe.size = s.taille
	probe.origin_offset = s.origine
	probe.intensity = s.intensite
	probe.box_projection = true
	# Intérieur : la sonde ne rend pas de ciel ; la lumière ambiante reste celle du lieu.
	probe.interior = true
	probe.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	# Les ombres ne servent à rien dans un reflet flou : la sonde se rend plus vite sans elles.
	probe.enable_shadows = false
	probe.add_to_group(GROUP)
	place.add_child(probe)
	return probe


static func _vector(value: Variant, fallback: Vector3) -> Vector3:
	if value is Array and (value as Array).size() == 3:
		return Vector3(float(value[0]), float(value[1]), float(value[2]))
	return fallback
