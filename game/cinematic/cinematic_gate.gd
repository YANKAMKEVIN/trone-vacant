class_name CinematicGate
extends RefCounted
## Joue une cinématique en motion design par-dessus un lieu ([StoryDirector]) : le carton d'un
## chapitre qui commence ([ChapterCards], à l'arrivée) ou une cinématique demandée par une scène
## (étape `{"evenement": "motion", "id": "generique"}`). Pendant qu'elle joue : commandes, héros
## et bannières s'arrêtent, comme pendant une scène ; `director.motion` la désigne (le bot touche
## PASSER comme un joueur). Au-dessus de tout le reste de l'écran.

const LAYER: int = 30


## Le carton du chapitre en cours s'il n'a pas encore été montré ; rend la main après.
static func play_chapter_card(director: StoryDirector) -> void:
	var flags := director.place.state.flags
	var chapter_id := ChapterCards.due(flags)
	if chapter_id.is_empty():
		return
	# Posé avant de jouer : une partie interrompue pendant le carton ne le rejoue pas en boucle.
	flags[ChapterCards.FLAG] = chapter_id
	await play(director, ChapterCards.reel(chapter_id))


## Joue [param reel] et attend sa fin (ou PASSER).
static func play(director: StoryDirector, reel: MotionReel) -> void:
	if reel == null or reel.shots.is_empty():
		return
	var exploring := not director.is_playing()
	if exploring:
		director._set_exploring(false)
	var layer := CanvasLayer.new()
	layer.name = "CoucheCinematique"
	layer.layer = LAYER
	director.add_child(layer)
	var player := MotionPlayer.create(reel)
	director.motion = player
	layer.add_child(player)
	await player.finished
	director.motion = null
	if is_instance_valid(layer):
		layer.queue_free()
	if exploring and director.is_inside_tree() and not director.is_playing():
		director._set_exploring(true)
