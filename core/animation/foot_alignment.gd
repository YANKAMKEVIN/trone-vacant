class_name FootAlignment
extends RefCounted
## Pieds droits : corrige le « pied de canard » des animations Mixamo, en deux défauts mesurés
## sur Kamé et Sika (`tests/integration/test_foot_alignment`) :
## - la pointe du pied tournée vers l'extérieur, de 13 à 29° ;
## - en course, le pied lancé derrière tendu dans le prolongement du tibia (18 à 30° entre
##   tibia et pied, au lieu d'environ 65° debout) : la semelle s'offre à la caméra comme une palme.
## Logique pure, dans le repère du squelette (personnage tourné vers +z, sa gauche vers +x).
##
## La correction tourne le pied autour de l'axe du tibia (rotation interne de la jambe, comme
## le fait un vrai genou) : la cheville ne bouge pas, donc les pieds posés ne glissent pas, et
## seule l'ouverture de la pointe change. On ne touche à rien sous [param max_out].

## Angle (radians) dont la pointe [param toe] (vecteur cheville → orteils) sort du plan du
## corps (avant-haut), compté positif vers l'extérieur. [param side] : +1 pied gauche, −1 droit.
static func outward_angle(toe: Vector3, side: float) -> float:
	if toe.length_squared() < 1e-12:
		return 0.0
	return asin(clampf(side * toe.normalized().x, -1.0, 1.0))


## Rotation (radians, autour de [param shin], vecteur genou → cheville) qui ramène l'ouverture
## de [param toe] à [param max_out] au plus, bornée à [param max_fix]. 0 si rien à corriger.
static func correction(shin: Vector3, toe: Vector3, side: float, max_out: float,
		max_fix: float) -> float:
	if shin.length_squared() < 1e-12 or outward_angle(toe, side) <= max_out:
		return 0.0
	var axis := shin.normalized()
	var length := toe.length()
	var along := axis * axis.dot(toe)
	var across := toe - along
	var turned := axis.cross(across)
	# side × x(θ) = side × (along.x + across.x cos θ + turned.x sin θ) = sin(max_out) × |toe|
	var a := side * across.x
	var b := side * turned.x
	var c := sin(max_out) * length - side * along.x
	var r := sqrt(a * a + b * b)
	if r < 1e-9:
		return 0.0
	var base := atan2(b, a)
	var best: float
	if absf(c) >= r:
		best = base + PI  # inatteignable : on va au plus droit possible
	else:
		var spread := acos(c / r)
		var first := wrapf(base + spread, -PI, PI)
		var second := wrapf(base - spread, -PI, PI)
		best = first if absf(first) < absf(second) else second
	return clampf(wrapf(best, -PI, PI), -max_fix, max_fix)


## Angle (radians) entre le tibia [param shin] (genou → cheville) et le pied [param toe]
## (cheville → orteils) : environ 65° debout, plus petit quand le pied se tend.
static func ankle_angle(shin: Vector3, toe: Vector3) -> float:
	if shin.length_squared() < 1e-12 or toe.length_squared() < 1e-12:
		return 0.0
	return shin.angle_to(toe)


## Rotation qui relève un pied trop tendu : [param axis] (normé) et angle (radians, ≥ 0) à
## appliquer au pied pour que [method ankle_angle] vaille [param min_angle] au moins.
## Rend {axis, angle} ; angle 0 si le pied n'est pas trop tendu.
static func lift(shin: Vector3, toe: Vector3, min_angle: float) -> Dictionary:
	var current := ankle_angle(shin, toe)
	var axis := shin.cross(toe)
	if current >= min_angle or axis.length_squared() < 1e-12:
		return {"axis": Vector3.UP, "angle": 0.0}
	return {"axis": axis.normalized(), "angle": min_angle - current}
