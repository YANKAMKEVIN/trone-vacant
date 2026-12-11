#!/usr/bin/env bash
# Refait assets/animations/mixamo/clips_combat.scn depuis les FBX de Mixamo (voie A, lot A2).
# « @début-fin » : passage gardé (s), choisi d'après la vitesse des mains et des pieds (pic =
# impact). Les impacts dans le passage gardé sont dans data/personnages/clips_combat.json.
set -euo pipefail
cd "$(dirname "$0")/../.."
# FBX bruts hors du dépôt public (licence Mixamo : pas de redistribution des fichiers seuls) :
# les copier depuis le dossier du projet dans assets/animations/mixamo/sources/ (ignoré par git).
S=${MIXAMO_SOURCES:-assets/animations/mixamo/sources}/combat
godot --headless --path . -s tools/assets/mixamo_clips.gd -- \
	res://assets/animations/mixamo/clips_combat.scn \
	frappe=$S/standing_melee_attack_horizontal.fbx@0.3-1.7 \
	frappe_lance=$S/bayonet_stab.fbx@0.25-1.8 \
	frappe_masse=$S/standing_melee_attack_downward.fbx@0.2-1.6 \
	frappe_sabre=$S/sword_and_shield_slash.fbx@0.0-1.3 \
	incantation=$S/standing_2h_magic_attack_01.fbx@0.2-2.0 \
	tir=$S/shooting_arrow.fbx@0.4-2.0 \
	parade=$S/sword_and_shield_block.fbx \
	esquive=$S/standing_dodge_backward.fbx \
	coup_recu=$S/hit_reaction.fbx@0.4-1.6 \
	chute=$S/standing_react_death_backward.fbx@0.9-3.63 \
	victoire=$S/victory.fbx@0.0-2.2
