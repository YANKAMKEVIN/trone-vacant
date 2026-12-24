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
		await ScenePerformance.play(d, str(step.get("id", "")))
		d.resume()
		return
	if event == "vision3d":
		if await LakeVision.play(d, str(step.get("id", ""))):
			d.resume_visualized()
		else:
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
		await d.card.play(str(step.get("texte", "")), float(step.get("duree", StoryCard.DEFAULT_S)))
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


