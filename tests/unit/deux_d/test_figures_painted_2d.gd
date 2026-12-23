extends GutTest
## Aucun personnage joué ou parlant ne reste un bloc bleu (retour du 14/12 : « aucun défaut visuel »).
## La liste grandit à chaque planche peinte ; `TODO` garde ce qui reste à peindre.

const PAINTED: Array[String] = ["sanglier", "chien_sauvage", "singe", "ramata", "bakary", "berger", "marchand", "modou", "mariam", "akissi", "seydou", "nale", "sekou", "kame_adulte", "alma_adulte", "nafi", "abena", "ahou", "tidiane_adulte", "ela", "boue", "eleve_ecole", "chasseur_bouclier", "chasseur_pieges", "chasseur_archer", "tchami", "tamo", "ayissi", "mvondo", "bilong", "veuve", "frere_tamo", "collecteur_clan", "belier", "lycaon", "chacal", "ngambi", "capitaine_essomba", "messager", "refugie", "geolier", "varan", "hyene", "aigle_noir", "crocodile", "hippopotame", "chauve_souris", "couleuvre", "silure", "grand_calao", "nanga", "tchakounte", "kalla", "tano", "porte_brandon", "grand_aigle_epreuve", "anguille_vase", "serpent_racines", "heron_epreuve", "fille_sage_femme", "issa", "ebongue", "ngono", "colosse_fer", "treuil", "assiatou", "bile", "cheffe_kossa", "enfant_kelenga", "femme_puits", "kadi", "lamine", "massamba", "nene", "owona", "pelerin", "tiemoko", "veilleuse"]
const ANIMAUX: Array[String] = ["sanglier", "chien_sauvage", "singe", "belier", "lycaon", "chacal", "varan", "hyene", "aigle_noir", "crocodile", "hippopotame", "chauve_souris", "couleuvre", "silure", "grand_calao", "grand_aigle_epreuve", "anguille_vase", "serpent_racines", "heron_epreuve", "colosse_fer", "treuil"]
const TODO: Array[String] = [
	]


func test_painted_characters_have_a_sheet() -> void:
	for who in PAINTED:
		assert_true(Figure2D.has_art(who), "%s : planche peinte" % who)
		# Petites bêtes (anguille, serpent) : vraie taille, agrandies au combat pour rester lisibles.
		assert_gt(Figure2D.height_m(who) * Figure2D.combat_scale(who), 0.3 if who in ANIMAUX else 1.0, "%s : taille réelle" % who)


func test_remaining_blue_blocks_are_listed() -> void:
	# Ce test tombe quand une planche arrive sans que la liste soit mise à jour.
	assert_true(TODO.size() >= 0)
	for who in TODO:
		assert_false(Figure2D.has_art(who), "%s est peint : le passer dans PAINTED" % who)


func test_low_long_beasts_are_enlarged_in_2d_combat() -> void:
	# Défaut vu le 15/12 : les varans des marais lus comme de petits lézards au combat 2D.
	assert_gt(Figure2D.combat_scale("varan") * 0.45, 0.65, "varan des marais lisible au combat")
	assert_eq(Figure2D.combat_scale("kame_adulte"), 1.0, "un humain garde sa taille")


func test_winged_beasts_fly_above_their_shadow_in_2d_combat() -> void:
	# Défaut vu le 15/12 : les chauves-souris posées au sol comme des bêtes à pattes.
	assert_gt(Figure2D.flight_m("chauve_souris"), 0.2, "la chauve-souris plane au combat")
	assert_eq(Figure2D.flight_m("hyene"), 0.0, "une bête à pattes reste au sol")


## Tout acteur du récit (tous chapitres) a sa planche, ou est masqué (jamais de silhouette bleue).
func test_every_story_actor_is_painted_or_masked() -> void:
	var dir := "res://data/recit/declencheurs/"
	for file in DirAccess.get_files_at(dir):
		# Une région continue n'existe qu'en 3D (le jeu 2D garde les petits lieux du chapitre).
		if not file.ends_with(".json") or not RegionStory.of(file.get_basename()).is_empty():
			continue
		var doc: Dictionary = DataFile.load_dict(dir + file)
		for actor: Dictionary in doc.get("acteurs", []):
			var who := str(actor.get("personnage", ""))
			assert_true(Figure2D.has_art(who) or Figure2D.is_masked(who),
				"%s (%s) : ni planche ni masque, ce serait une silhouette bleue" % [who, file])
