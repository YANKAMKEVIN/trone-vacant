class_name BeastHitReaction
extends RefCounted
## Point 19 : une bête (corps sans squelette humain) touchée en 3D recule dans le sens du
## coup, se tasse un instant puis revient à sa place, au lieu d'une secousse latérale. Plus
## elle est grande (méta « taille »), moins elle bouge : un buffle encaisse, un chacal est
## projeté. Les corps immobiles (structures) ne reculent pas. Mouvements réduits : recul de
## moitié, sans tassement. Le 2D garde sa secousse. Les bêtes à squelette maison ont mieux, leur propre
## couche ([BeastReaction]) : ici restent les essaims et les corps sans os connus.
## Réglages [D] : `presentation.json` → « reaction_betes ».


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("reaction_betes", {})


## Recul (m) d'un corps de taille [param height] ; [param strong] : coup fort.
static func recoil(height: float, strong: bool, reduced: bool) -> float:
	var data := settings()
	var base := float(data.get("recul_fort" if strong else "recul", 0.2 if strong else 0.1))
	var scale := clampf(float(data.get("taille_reference", 1.6)) / maxf(height, 0.3), 0.4, 1.6)
	return base * scale * (0.5 if reduced else 1.0)


## Joue la réaction ; rend le tween (null si rien n'est joué).
static func play(stage: BattleStage, figure: Node3D, source: Vector3, strong: bool) -> Tween:
	if bool(figure.get_meta("immobile", false)):
		return null  # structures et totems : l'éclair suffit, ils ne reculent pas
	var home := figure.position
	var away := home - (stage.to_local(source) if source != Vector3.INF else home + Vector3.RIGHT)
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else Vector3.LEFT
	var height := float(figure.get_meta("taille", 1.6))
	var distance := recoil(height, strong, stage.reduced_motion)
	var data := settings()
	var duration := float(data.get("duree", 0.2)) / maxf(stage.speed, 0.01)
	var squash := 0.0 if stage.reduced_motion else float(data.get("tassement", 0.08)) * (1.4 if strong else 1.0)
	var rest := figure.scale
	var tw := stage.create_tween()
	tw.tween_property(figure, "position", home + away * distance, duration * 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if squash > 0.0:
		tw.parallel().tween_property(figure, "scale",
			Vector3(rest.x * (1.0 + squash * 0.5), rest.y * (1.0 - squash), rest.z * (1.0 + squash * 0.5)),
			duration * 0.3)
	tw.tween_property(figure, "position", home, duration * 0.7) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if squash > 0.0:
		tw.parallel().tween_property(figure, "scale", rest, duration * 0.7)
	return tw
