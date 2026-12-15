class_name ImpactResponse
extends RefCounted
## Enveloppe d'un choc corporel : absorption vive, retenue puis récupération amortie.


static func spec(strong: bool) -> Dictionary:
	return ReactionFeedback.data().corps.critique if strong else ReactionFeedback.data().corps.coup


static func duration(settings: Dictionary) -> float:
	return float(settings.absorption_s) + float(settings.retenue_s) + float(settings.reprise_s)


static func envelope(seconds: float, settings: Dictionary) -> float:
	var attack := float(settings.absorption_s)
	var hold := attack + float(settings.retenue_s)
	if seconds < attack:
		return sin(clampf(seconds / attack, 0.0, 1.0) * PI / 2)
	if seconds < hold:
		return 1.0
	var k := clampf((seconds - hold) / float(settings.reprise_s), 0.0, 1.0)
	return pow(1 - k, 3) * cos(k * PI * 1.5)


## Poussée horizontale en monde, loin de l'origine du coup. Sans source : recul du porteur.
static func away(at: Vector3, source: Vector3, basis: Basis) -> Vector3:
	var push := at - source if source.is_finite() else basis.z
	push.y = 0.0
	if push.length_squared() < 0.0001:
		push = Vector3(basis.z.x, 0.0, basis.z.z)
	return push.normalized() if push.length_squared() > 0.0001 else Vector3.BACK
