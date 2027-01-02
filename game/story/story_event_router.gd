class_name StoryEventRouter
extends RefCounted
## Aiguille les étapes « evenement » d'une scène de [StoryDirector] vers leur spécialiste
## (combat, carton, rêve, foyer, province, armée, équipe…). Découpé du directeur : aucune logique
## propre, seulement la table de renvoi.

## Étape « evenement » : « titre » (titre du jeu), « combat » ([StoryBattle]), « carton »
## ([StoryCard]), « motion » (data/cinematiques/, [CinematicGate]), « foyer » (PV rendus : [Hearth]),
## « reve » ([StoryDream]), « niveau » (le saut de 7 ans) ; « rejoint », « quitte », « experience »
## ([PartyEvents]) ; « acte », « indice », « serment », « choix_frere » ([ProvinceEvents]) ; « son »
## ([SoundCues]) ; « musique » (`"fin": "<fin>"` : musique de fin, [MusicCues]) ; les autres vont à qui s'y branche (« feu », « forge »), sinon la scène reprend.
static func route(d: StoryDirector, event: String, step: Dictionary) -> void:
	if event == "titre":
		d.title.show_place(I18n.t(StoryDirector.GAME_TITLE), "")
		d.resume()
		return
	if event == "combat":
		d.combat.start(step)
		return
	if event == "jeu_scene":
		var shown := await ScenePerformance.play(d, str(step.get("id", "")))
		if shown and d.runner != null and str(d.runner.current().get("id", "")) == str(step.get("id", "")):
			var seen: Dictionary = d.get_meta("prises_vues", {})
			seen[str(step.id)] = true
			d.set_meta("prises_vues", seen)
		if shown and bool(step.get("fin_au_noir", false)): d.card.hold()
		if shown and step.has("cadre_sortie") and d.staging != null:
			var frame: Dictionary = step.cadre_sortie
			d.staging._film(str(frame.get("qui", d.place.player.hero)), str(frame.get("avec", "")), {"plan":str(frame.get("plan", "large")), "coupe":true})
			d.staging._external_cut = true # La prochaine réplique coupe depuis ce plan tenu.
		if shown and bool(step.get("didascalie_montree", false)): d.resume_visualized(true)
		else: d.resume()
		return
	if event == "vision3d":
		if await LakeVision.play(d, str(step.get("id", ""))):
			# Le rêve se referme sur du noir : si la scène voyage ensuite, on ne revoit pas le lieu.
			if _travels_after(d): d.card.hold()
			else: d.card.release()
			d.resume_visualized()
		else:
			d.card.release()
			d.resume()
		return
	if event == "son":
		SoundCues.play(str(step.get("id", "")))
		d.resume_later()
		return
	if event == "musique":
		MusicCues.play_ending(str(step.get("fin", "")))
		d.resume_later()
		return
	if event == "carton":
		await d.card.play(str(step.get("texte", "")), float(step.get("duree", StoryCard.DEFAULT_S)), _dreams_next(d),
			preload("res://game/story/scene_moment_3d.gd").callback(d,step))
		d.resume()
		return
	if event == "motion":
		await CinematicGate.play(d, MotionReel.load_reel(str(step.get("id", ""))))
		d.resume()
		return
	if event == "foyer":
		Hearth.rest(d.host.state)
		d.resume_later()
		return
	if event == "reve":
		_dream(d, step)
		return
	if event == "niveau":
		PartyProgress.new().raise_to(d.host.state.party, int(step.get("niveau", 1)))
		d.resume_later()
		return
	if ProvinceEvents.handles(event):
		ProvinceEvents.apply(d.host.state.flags, event, step)
		d.resume_later()
		return
	if ArmyEvents.handles(event):
		ArmyEvents.apply(d.host.state, event, step)
		d.resume_later()
		return
	if PartyEvents.handles(event):
		var changed := PartyEvents.apply(d.host.state.party, event, step)
		if changed and event in ["rejoint", "quitte"]:
			d.host.party_changed()
		d.resume_later()
		return
	if d.story_event.get_connections().is_empty():
		push_warning("Événement « %s » sans mise en scène : la scène reprend." % event)
		d.resume_later()
		return
	d.story_event.emit(event, step)


## Rêve partagé ou fragment de mémoire ([StoryDream]) ; un fragment pose `fragment.<n>`.
static func _dream(d: StoryDirector, step: Dictionary) -> void:
	var voice := str(step.get("voix", ""))
	if not voice.is_empty():
		voice = str((d.catalog.characters.get(voice, {}) as Dictionary).get("nom", voice))
	await d.dream.play(step.get("lignes", []), voice)
	if step.has("fragment"):
		d.host.state.flags["fragment.%d" % int(step["fragment"])] = true
	d.resume()


## Vrai si une étape `lieu` attend encore dans la scène en cours.
static func _travels_after(d: StoryDirector) -> bool:
	if d.runner == null: return false
	var steps: Array = d.runner.scene.steps
	for i in range(d.runner.index + 1, steps.size()):
		if (steps[i] as Dictionary).has("lieu") and not bool(steps[i].get("sur_place", false)): return true
	return false


## Vrai si l'étape suivante est un rêve en 3D : le carton garde alors son noir jusqu'à lui.
static func _dreams_next(d: StoryDirector) -> bool:
	if d.runner == null or not d.host.casts_3d(): return false
	var steps: Array = d.runner.scene.steps
	return d.runner.index + 1 < steps.size() and str((steps[d.runner.index + 1] as Dictionary).get("evenement", "")) == "vision3d"
