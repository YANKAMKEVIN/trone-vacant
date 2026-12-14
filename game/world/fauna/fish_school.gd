class_name FishSchool
extends Node3D
## Bancs de poissons dans les eaux du lieu : des ombres qui tournent sous la surface, filent
## quand Kamé approche, et de loin en loin un poisson qui saute (à intervalle fixe, jamais au
## hasard). Un MultiMesh pour tous les bancs.

## Hauteur des ombres au-dessus du plan de l'eau (contre le scintillement), en mètres [D].
const LIFT: float = 0.012
## Durée et hauteur d'un saut [D].
const JUMP_TIME: float = 0.8
const JUMP_HEIGHT: float = 0.45

var centres: Array[Vector3] = []
var length: float = 0.35
var speed: float = 0.7
var flee: float = 4.0
var jump_every: float = 9.0
var bodies: MultiMeshInstance3D
var school_of: PackedInt32Array = PackedInt32Array()
var radii: PackedFloat32Array = PackedFloat32Array()
var phases: PackedFloat32Array = PackedFloat32Array()
var time: float = 0.0
## Décalage de chaque banc qui fuit Kamé, lissé.
var _shift: Array[Vector3] = []
var _hurry: PackedFloat32Array = PackedFloat32Array()


static func create(def: Dictionary, spots: Array[Vector3], per_school: int, seed: int) -> FishSchool:
	var school := FishSchool.new()
	school.name = "Poissons"
	school.centres = spots
	school.length = float(def.get("longueur", 0.35))
	school.speed = float(def.get("vitesse", 0.7))
	school.flee = float(def.get("fuite", 4.0))
	school.jump_every = maxf(1.0, float(def.get("saut_s", 9.0)))
	var r: Array = def.get("rayon", [1.2, 2.6])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var count := per_school * spots.size()
	school.bodies = FaunaMeshes.instance("poisson", count)
	school.bodies.name = "Ombres"
	school.add_child(school.bodies)
	var color := Color(String(def.get("couleur", "#1E2A28")))
	for i in count:
		school.school_of.append(i / per_school)
		school.radii.append(rng.randf_range(float(r[0]), float(r[r.size() - 1])))
		school.phases.append(rng.randf() * TAU)
		school.bodies.multimesh.set_instance_color(i, color)
	for s in spots.size():
		school._shift.append(Vector3.ZERO)
		school._hurry.append(0.0)
	school.advance(0.0, Vector3(INF, 0, INF))
	return school


## Avance de [param delta] secondes, Kamé étant en [param player].
func advance(delta: float, player: Vector3) -> void:
	time += delta
	for s in centres.size():
		var wanted := FaunaPaths.repel(centres[s] + _shift[s], player, flee) * 1.5
		var k := minf(1.0, delta * (4.0 if wanted.length() > 0.0 else 0.4))
		_shift[s] = _shift[s].lerp(_shift[s] + wanted, k).limit_length(flee * 1.5)
		_hurry[s] = lerpf(_hurry[s], 1.0 if wanted.length() > 0.0 else 0.0, minf(1.0, delta * 3.0))
	var jumper := int(time / jump_every) % maxi(1, school_of.size())
	var jump_t := fmod(time, jump_every) / JUMP_TIME
	var mm := bodies.multimesh
	for i in school_of.size():
		var s := school_of[i]
		var r := radii[i]
		var w := speed * (1.0 + _hurry[s] * 2.5) / r
		var a := time * w + phases[i]
		var centre := centres[s] + _shift[s]
		var at := centre + Vector3(cos(a) * r, LIFT, sin(a) * r)
		# Tangente du cercle (sens direct) : le poisson regarde où il va.
		var yaw := atan2(-sin(a), cos(a)) + PI
		var basis := Basis(Vector3.UP, yaw)
		var out := 0.0
		if i == jumper and jump_t < 1.0:
			at.y += sin(jump_t * PI) * JUMP_HEIGHT
			basis = basis * Basis(Vector3.RIGHT, (0.5 - jump_t) * 1.6)
			out = 1.0
		mm.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * length), at))
		mm.set_instance_custom_data(i, Color(phases[i] / TAU, _hurry[s], out, 0.0))


## Sauts déjà retombés dans l'eau (un saut part à chaque multiple de [member jump_every]).
func landed() -> int:
	return 0 if time < JUMP_TIME else int((time - JUMP_TIME) / jump_every) + 1


## Où retombe le dernier sauteur : le centre de son banc (à son rayon près).
func splash_point() -> Vector3:
	var jumper := int(maxf(0.0, time - JUMP_TIME) / jump_every) % maxi(1, school_of.size())
	var s := school_of[jumper] if jumper < school_of.size() else 0
	if centres.is_empty():
		return global_position
	return to_global(centres[s] + _shift[s])
