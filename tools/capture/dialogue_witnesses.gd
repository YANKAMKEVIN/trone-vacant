extends RefCounted
## Témoins de [capture_dialogue.gd] : lecture de `data/capture/dialogues.json`, partie de départ et
## attente de la réplique suivante. À part de l'outil (un SceneTree) pour être testé.

const DATA_PATH: String = "res://data/capture/dialogues.json"
## Attente la plus longue d'une réplique, en secondes de jeu puis d'horloge [D] : la découverte du
## lieu, un carton et un glissé tiennent bien en dessous.
const LINE_TIMEOUT_S: float = 30.0
const WALL_TIMEOUT_MS: int = 240_000
## Temps de jeu laissé, caméra posée, à la posture et au regard [D].
const HOLD_S: float = 0.8
## Découverte du paysage d'une première venue, au plus [D].
const ARRIVAL_TIMEOUT_S: float = 30.0


static func load_all() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	return (parsed as Dictionary).get("temoins", []) if parsed is Dictionary else []


static func label_of(witness: Dictionary) -> String:
	return str(witness.get("nom", witness.scene))


static func state_for(witness: Dictionary) -> GameState:
	var state := GameState.new()
	state.place = str(witness.lieu)
	state.position = Vector3(float(witness.position[0]), 0.0, float(witness.position[1]))
	state.yaw = float(witness.get("yaw", 0.0))
	state.moment = str(witness.get("moment", ""))
	state.flags = (witness.drapeaux as Dictionary).duplicate()
	if witness.has("equipe"):
		state.party = PartyState.from_dict(witness.equipe)
	# Le carton de chapitre est tenu pour vu : sinon il couvre la scène pendant la capture.
	var card := ChapterCards.due(state.flags)
	if not card.is_empty():
		state.flags[ChapterCards.FLAG] = card
	return state


## Attend que le lieu ait fini d'arriver : sa scène d'arrivée joue, ou son nom est montré sans
## elle. Jouer la scène plus tôt fait poser le nom du lieu au milieu des répliques, ce que le jeu
## ne fait pas. [param on_title] : appelé quand la scène attend derrière le nom du lieu.
static func arrive(tree: SceneTree, story: Node, on_title: Callable = Callable()) -> void:
	var started := Time.get_ticks_msec()
	var waited := 0.0
	var seen := false
	RenderingServer.render_loop_enabled = false
	while waited < ARRIVAL_TIMEOUT_S and Time.get_ticks_msec() - started < WALL_TIMEOUT_MS:
		await tree.process_frame
		waited += tree.root.get_process_delta_time()
		if not story.is_playing():
			if story.title.is_showing():
				break
			continue
		if story.panel.visible and story.motion == null:
			break
		if not seen and on_title.is_valid() and DialogueCut.clears_title(story.runner.scene.id):
			RenderingServer.render_loop_enabled = true
			seen = await on_title.call()
	RenderingServer.render_loop_enabled = true


## Vrai si la scène du témoin est celle que le lieu joue à l'arrivée : le jeu garde alors le nom
## du lieu pendant la scène. Sinon le héros a marché jusque-là et le nom est parti.
static func is_arrival(witness: Dictionary) -> bool:
	return StoryCatalog.triggers(str(witness.lieu)).any(func(t: Dictionary) -> bool:
		return t.get("arrivee", false) and str(t.recit) == str(witness.scene))


## Vrai quand la scène attend la fin d'un combat : sans joueur, il ne finira jamais.
static func in_combat(director: Node) -> bool:
	var battle: Variant = director.get("combat")
	return battle != null and not ((battle as Object).get("_step") as Dictionary).is_empty()


## Attend la réplique suivante, son texte entier et la caméra posée : une image prise en plein
## glissé ne montre pas le plan annoncé. Rien n'est dessiné pendant l'attente (rendu logiciel
## lent). Rend "replique", "fin" (scène finie), "combat" ou "rien" (délai passé).
static func settle(tree: SceneTree, story: Node) -> String:
	RenderingServer.render_loop_enabled = false
	var outcome := await _wait(tree, story)
	RenderingServer.render_loop_enabled = true
	return outcome


static func _wait(tree: SceneTree, story: Node) -> String:
	var started := Time.get_ticks_msec()
	var waited := 0.0
	var held := 0.0
	while waited < LINE_TIMEOUT_S and Time.get_ticks_msec() - started < WALL_TIMEOUT_MS:
		await tree.process_frame
		var delta := tree.root.get_process_delta_time()
		waited += delta
		if not story.is_playing():
			return "fin"
		if in_combat(story):
			return "combat"
		var panel: Control = story.panel
		if story.motion != null or not panel.visible:
			held = 0.0
			continue
		if not story.choices.visible and not panel.is_waiting():
			panel.tap()
			continue
		var staging: Node = story.staging
		if float(staging.get("_glide")) > 0.0 or bool(staging.get("_leaving")):
			held = 0.0
			continue
		held += delta
		if held >= HOLD_S:
			return "replique"
	return "rien"
