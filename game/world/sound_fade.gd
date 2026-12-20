class_name SoundFade
extends RefCounted
## Extinction en fondu des sons posés d'un lieu qui part (feux 3D, voix) : même durée que le voile
## du voyage ([member Boot.travel]), au lieu d'une coupure nette quand le lieu est libéré.


## Baisse les lecteurs en cours à [constant AmbiencePlayer.SILENT_DB] en [param seconds].
## Rend le Tween (null si aucun lecteur ne joue) ; il survit à la pause comme le voile.
static func fade(players: Array, seconds: float) -> Tween:
	var tween: Tween = null
	for node: Variant in players:
		if not is_instance_valid(node):
			continue
		var player := node as Node
		if player == null or not player.is_inside_tree() or not (player is AudioStreamPlayer3D or player is AudioStreamPlayer2D or player is AudioStreamPlayer):
			continue
		if not bool(player.get("playing")):
			continue
		tween = tween if tween != null else player.create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(player, "volume_db", AmbiencePlayer.SILENT_DB, seconds)
	return tween
