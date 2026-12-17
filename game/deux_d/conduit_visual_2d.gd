class_name ConduitVisual2D
extends RefCounted
## Le corps garde sa réserve chargée entre les tours, comme l'intention annoncée.


static func sync(stage: BattleStage, battle: Battle) -> void:
	if not stage is BattleStage2D or battle.tactics.conduit.spec.is_empty():
		return
	var cycle := battle.tactics.conduit
	var body := SpearDuel2D.sprite(stage, String(cycle.spec.id))
	if body == null:
		return
	var charging := cycle.phase == "charge"
	_halo(stage.figure(String(cycle.spec.id)), "Charge", charging, UiTokens.color("TURQUOISE"), body)
	for c in battle.side_of(Combatant.ALLY, true):
		_halo(stage.figure(c.uid), "Visee", charging and c.uid == cycle.target, UiTokens.color("BRAISE"), null)
	var idle := "garde"
	if cycle.phase == "charge":
		idle = str(SpearReference2D.data().attaques_conduit[String(cycle.spec.preparation)].frappe)
	body.set_meta("repos_peint", idle)
	var pose := str(body.get_meta("pose_peinte", ""))
	if pose in ["garde", "charge"] and not bool(body.get_meta("pose_terminale", false)):
		CombatPoses2D.show(body, idle)


## Halo qui bat : derrière le corps ([param body]) pour la réserve chargée, au sol pour la cible.
static func _halo(figure: Node3D, name: String, on: bool, color: Color, body: Sprite3D) -> void:
	if figure == null:
		return
	var halo := figure.get_node_or_null(name) as Sprite3D
	if halo == null:
		if not on:
			return
		halo = Sprite3D.new()
		halo.name = name
		halo.texture = Ambience2D.glow_texture()
		halo.shaded = false
		var height := float(figure.get_meta("taille", 1.8))
		halo.pixel_size = height / float(halo.texture.get_width())
		halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		halo.render_priority = -1  # derrière le corps, jamais par-dessus
		if body != null:
			halo.position = Vector3(0.0, height * 0.55, -0.3)
			halo.scale = Vector3.ONE * 1.2
		else:
			# Aux pieds de la cible, écrasé : une plaque à plat ne se voit pas à cette hauteur d'œil.
			halo.position = Vector3(0.0, height * 0.05, -0.3)
			halo.scale = Vector3(1.0, 0.32, 1.0)
		halo.modulate = Color(color, 0.85)
		figure.add_child(halo)
		if not Settings.values.switch("mouvements_reduits"):
			var beat := halo.create_tween().set_loops()
			beat.tween_property(halo, "modulate:a", 0.35, 0.45)
			beat.tween_property(halo, "modulate:a", 0.85, 0.45)
	halo.visible = on
