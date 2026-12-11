#!/usr/bin/env bash
# Refait assets/animations/mixamo/clips_exploration.scn depuis les FBX de Mixamo (exploration,
# lot 6). Tout le déplacement des hanches est gardé (« +bouge ») : ExplorationClips le traite
# selon data/player/clips_exploration.json (part gardée, sur place, avance rendue au jeu).
set -euo pipefail
cd "$(dirname "$0")/../.."
# FBX bruts hors du dépôt public (licence Mixamo : pas de redistribution des fichiers seuls) :
# les copier depuis le dossier du projet (trone-vacant/mixamo/exploration/) dans
# assets/animations/mixamo/sources/exploration/ (ignoré par git).
S=${MIXAMO_SOURCES:-assets/animations/mixamo/sources}/exploration
godot --headless --path . -s tools/assets/mixamo_clips.gd -- \
	res://assets/animations/mixamo/clips_exploration.scn \
	arret_course+bouge=$S/run_to_stop.fbx \
	arret_marche+bouge=$S/walk_to_stop.fbx \
	demi_tour_course+bouge=$S/running_turn_180.fbx \
	demi_tour_marche+bouge=$S/walking_turn_180.fbx \
	saut+bouge=$S/running_jump.fbx \
	sauter_en_bas+bouge=$S/jumping_down.fbx \
	grimper+bouge=$S/climbing_to_top.fbx \
	glissade+bouge=$S/running_slide.fbx \
	plongeon+bouge=$S/jump_over.fbx \
	nage+bouge=$S/swimming.fbx \
	sur_place_eau+bouge=$S/treading_water.fbx \
	escalade+bouge=$S/climbing_onto_box.fbx
