class_name KameTree
extends RefCounted
## L'arbre d'animation de [KameModel], construit à part (la locomotion et ses mélanges).


## Arbre d'animation de Kamé sur [param player] : repos ↔ marche ↔ course, geste d'exploration,
## nage, garde et geste de combat joué une fois, du plus bas au plus haut.
static func build(player: AnimationPlayer, loco: Locomotion) -> AnimationTree:
	# Repos, marche et course bouclent, comme dans CharacterModel : sans import réglé à la main
	# (Sika, les adultes), le repos s'arrêtait figé au bout d'un cycle.
	for clip: String in [loco.clips.idle, loco.clips.walk, loco.clips.run]:
		if player.has_animation(clip):
			player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	var root := AnimationNodeBlendTree.new()
	var nodes := {
		"idle": _clip(loco.clips.idle), "walk": _clip(loco.clips.walk),
		"seek_idle": AnimationNodeTimeSeek.new(),
		"idle_rate": AnimationNodeTimeScale.new(),
		"run_clip": _clip(loco.clips.run), "seek_walk": AnimationNodeTimeSeek.new(),
		"seek_run": AnimationNodeTimeSeek.new(), "run": AnimationNodeBlend2.new(),
		"move": AnimationNodeBlend2.new(), "gest_clip": _clip(""),
		"seek_gest": AnimationNodeTimeSeek.new(), "gest": AnimationNodeBlend2.new(),
		"swim_clip": _clip(""), "seek_swim": AnimationNodeTimeSeek.new(),
		"tread_clip": _clip(""), "seek_tread": AnimationNodeTimeSeek.new(),
		"swim_mix": AnimationNodeBlend2.new(), "water": AnimationNodeBlend2.new(),
	}
	for key: String in nodes:
		root.add_node(key, nodes[key])
	root.connect_node("seek_walk", 0, "walk")
	root.connect_node("seek_run", 0, "run_clip")
	root.connect_node("run", 0, "seek_walk")
	root.connect_node("run", 1, "seek_run")
	root.connect_node("seek_idle", 0, "idle")
	root.connect_node("idle_rate", 0, "seek_idle")
	root.connect_node("move", 0, "idle_rate")
	root.connect_node("move", 1, "run")
	# Clip d'exploration (geste, arrêt, demi-tour) mêlé au déplacement ([ExplorationClips]).
	root.connect_node("seek_gest", 0, "gest_clip")
	root.connect_node("gest", 0, "move")
	root.connect_node("gest", 1, "seek_gest")
	# Nage : sur place ↔ nage selon l'élan, par-dessus le reste ([method swim]).
	root.connect_node("seek_swim", 0, "swim_clip")
	root.connect_node("seek_tread", 0, "tread_clip")
	root.connect_node("swim_mix", 0, "seek_tread")
	root.connect_node("swim_mix", 1, "seek_swim")
	root.connect_node("water", 0, "gest")
	root.connect_node("water", 1, "swim_mix")
	root.add_node("guard_clip", _clip(""))
	root.add_node("guard_seek", AnimationNodeTimeSeek.new())
	root.add_node("guard_rate", AnimationNodeTimeScale.new())
	root.connect_node("guard_seek", 0, "guard_clip")
	root.connect_node("guard_rate", 0, "guard_seek")
	root.add_node("guard", AnimationNodeBlend2.new())
	root.connect_node("guard", 0, "water")
	root.connect_node("guard", 1, "guard_rate")
	# Geste de combat joué une fois par-dessus (lot A2, [CombatClips]).
	root.add_node("combat_clip", _clip(""))
	root.add_node("combat_rate", AnimationNodeTimeScale.new())
	root.connect_node("combat_rate", 0, "combat_clip")
	var shot := AnimationNodeOneShot.new()
	shot.fadein_time = 0.08
	shot.fadeout_time = 0.18
	root.add_node("combat", shot)
	root.connect_node("combat", 0, "guard")
	root.connect_node("combat", 1, "combat_rate")
	root.connect_node("output", 0, "combat")
	var result := AnimationTree.new()
	result.name = "Animations"
	result.tree_root = root
	return result


static func _clip(clip_name: String) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip_name
	return node
