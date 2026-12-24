class_name BattleLetterbox
extends RefCounted
## Point 40 : hiérarchie entre technique courante et pouvoir supérieur. Une attaque liée (la
## cinématique à deux, en plusieurs temps) s'ouvre sur deux bandes noires qui glissent du haut
## et du bas de l'écran (« hauteur » de l'écran chacune, en « entree » s), et se referme à la
## fin : on sent tout de suite qu'on change d'échelle. Les techniques courantes n'en ont pas.
## Les bandes passent sous l'interface. Absent en 2D ; mouvement réduit : fondu sans glissement.
## Réglages [D] : `presentation.json` → « bandes_cinema ».

const NODE_NAME := "BandesCinema"


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("bandes_cinema", {})


static func enabled(stage: BattleStage) -> bool:
	return stage != null and not stage is BattleStage2D and stage.is_inside_tree() \
		and bool(settings().get("actif", true))


## Ouvre les bandes ; rend leur calque (null si absent).
static func open(stage: BattleStage) -> CanvasLayer:
	if not enabled(stage):
		return null
	var layer := stage.get_node_or_null(NODE_NAME) as CanvasLayer
	if layer == null:
		layer = _build(stage)
	var spec := settings()
	var view := stage.get_viewport().get_visible_rect().size
	var bar_h := view.y * float(spec.get("hauteur", 0.1))
	var time := float(spec.get("entree", 0.25)) / maxf(stage.speed, 0.01)
	var top := layer.get_node("Haut") as ColorRect
	var bottom := layer.get_node("Bas") as ColorRect
	for bar: ColorRect in [top, bottom]:
		bar.size = Vector2(view.x, bar_h)
	_kill(layer)
	var tw := layer.create_tween().set_parallel()
	if stage.reduced_motion:
		top.position = Vector2.ZERO
		bottom.position = Vector2(0, view.y - bar_h)
		for bar: ColorRect in [top, bottom]:
			bar.modulate.a = 0.0
			tw.tween_property(bar, "modulate:a", 1.0, time)
	else:
		top.position = Vector2(0, -bar_h)
		bottom.position = Vector2(0, view.y)
		for bar: ColorRect in [top, bottom]:
			bar.modulate.a = 1.0
		tw.tween_property(top, "position:y", 0.0, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(bottom, "position:y", view.y - bar_h, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	layer.set_meta(&"tween", tw)
	layer.visible = true
	return layer


## Referme les bandes (rien si elles ne sont pas ouvertes).
static func close(stage: BattleStage) -> void:
	var layer := stage.get_node_or_null(NODE_NAME) as CanvasLayer if stage != null else null
	if layer == null or not layer.visible:
		return
	var time := float(settings().get("sortie", 0.3)) / maxf(stage.speed, 0.01)
	var view := stage.get_viewport().get_visible_rect().size
	var top := layer.get_node("Haut") as ColorRect
	var bottom := layer.get_node("Bas") as ColorRect
	_kill(layer)
	var tw := layer.create_tween().set_parallel()
	if stage.reduced_motion:
		for bar: ColorRect in [top, bottom]:
			tw.tween_property(bar, "modulate:a", 0.0, time)
	else:
		tw.tween_property(top, "position:y", -top.size.y, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(bottom, "position:y", view.y, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void: layer.visible = false)
	layer.set_meta(&"tween", tw)


static func _build(stage: BattleStage) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = NODE_NAME
	layer.layer = 0  # sous l'interface du combat (calque 1)
	for side in ["Haut", "Bas"]:
		var bar := ColorRect.new()
		bar.name = side
		bar.color = Color(String(settings().get("couleur", "05040a")))
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(bar)
	stage.add_child(layer)
	return layer


static func _kill(layer: CanvasLayer) -> void:
	if layer.has_meta(&"tween"):
		var tw: Variant = layer.get_meta(&"tween")
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
		layer.remove_meta(&"tween")
