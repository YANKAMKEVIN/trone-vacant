extends GutTest
## Les murs suivent la peinture et laissent passer Kamé : depuis le départ, son corps (cercle de
## [constant Hero2D.BODY_RADIUS]) atteint chaque déclencheur et chaque poste ennemi du lieu.
## Défaut vu le 14/12 : dans la forêt des brumes, on marchait sur un rocher ; à
## l'École des monts, la porte du refuge était enfermée dans le mur de la maison.

const STEP: float = 10.0
const PLACES: Array[String] = ["foret_brumes", "sentier_brumes", "foret_fleuve", "cour_armes", "ecole_monts",
	"cercle_rois", "refuge_maitres", "grande_cour", "jardins_fleuve", "portes_veilleuses", "salle_du_trone",
	"appartements_aube", "couloir_servantes", "cretes", "forge_sommet", "passe_basse", "gorge_echos", "chemin_pelerins", "terrasses_source",
	"kossa", "digue_kossa", "chambre_aya", "col_des_vents", "kelenga", "piste_termitieres", "camp_deserteurs", "falaises_vent", "abords_grenier", "grand_grenier", "toit_tour", "bassin_source", "maison_soins",
	"cour_novices"]
const PLACES_CH1213: Array[String] = ["camp_aube", "faubourg_teinturiers", "toits_ekondo", "geoles_palais", "appartements_ngono", "couloir_sans_lune", "chambre_scellee"]
const PLACES_CH89: Array[String] = ["lisiere", "ekok", "couvert", "camp_rebelle", "vieux_fromager", "ravin_rouge", "montee", "bois_sacre", "clairiere_armes", "lisiere_brulee", "piste_limon", "itondo", "mangrove", "iles_basses", "gue_hippopotames", "ile_paletuviers", "salines", "peage_pointe", "tour_chaine", "salle_peage", "vannes"]
const PLACES_CH1011: Array[String] = ["sentier_falaises", "mbehla", "vallee", "bergeries", "falaises_aigles", "pierre_serment", "cretes_feux", "fort_col", "tour_feu_signal", "tour_mvondo", "rive_est", "rive_ouest", "gue_deux_rives"]
const PLACES_CH14: Array[String] = ["plaine_siege", "breche_sud", "porte_fleuve", "antichambre_trone"]
const PLACES_CH67: Array[String] = ["mbanda", "ilot_pecheurs", "chenal_roseaux", "sombe", "puits_eteints", "mine_profonde", "coeur_fourneau", "rizieres_terrasses", "grand_puits", "colonne_puits", "piste_scories", "mines_pente", "crete_paratonnerres", "grand_fourneau", "chambre_foudre"]


func _reach(layout: MapLayout2D) -> Dictionary:
	var seen := {}
	var start := Vector2i(layout.spawn / STEP)
	for around in 49:  # le départ peut frôler un meuble : le corps est repoussé à côté
		var cell := start + Vector2i(around % 7 - 3, around / 7 - 3)
		if _fits(layout, Vector2(cell) * STEP):
			start = cell
			break
	var open: Array[Vector2i] = [start]
	seen[start] = true
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + way
			if not seen.has(next) and _fits(layout, Vector2(next) * STEP):
				seen[next] = true
				open.append(next)
	return seen


func _fits(layout: MapLayout2D, at: Vector2) -> bool:
	if layout.blocked(at):
		return false
	for wall in layout.walls:
		for i in wall.size():
			var near := Geometry2D.get_closest_point_to_segment(at, wall[i], wall[(i + 1) % wall.size()])
			if near.distance_to(at) < Hero2D.BODY_RADIUS:
				return false
	return true


func _near(seen: Dictionary, at: Vector2, reach: float) -> bool:
	return seen.keys().any(func(cell: Vector2i) -> bool: return (Vector2(cell) * STEP).distance_to(at) <= reach)


func test_every_trigger_and_post_can_be_reached() -> void:
	for id in PLACES + PLACES_CH67 + PLACES_CH89 + PLACES_CH1011 + PLACES_CH1213 + PLACES_CH14:
		var layout := MapLayout2D.load_place(id)
		var seen := _reach(layout)
		for trigger in layout.place_triggers(StoryCatalog.triggers(id)):
			if bool(trigger.get("arrivee", false)):
				continue  # se lance tout seul en arrivant
			var at := Vector2(float(trigger.position[0]), float(trigger.position[1]))
			var reach := float(trigger.get("rayon", 1.0))
			assert_true(seen.keys().any(func(cell: Vector2i) -> bool: return layout.to_m(Vector2(cell) * STEP).distance_to(at) <= reach),
				"%s : %s" % [id, trigger.id])
		for kind: String in ["recolte", "trouvailles"]:
			for pickup in layout.place_pickups(kind):
				var px := layout.to_px(Vector2(float(pickup.position[0]), float(pickup.position[1])))
				assert_true(_near(seen, px, STEP * 2.0), "%s : %s %s %s" % [id, kind, pickup.id, px])
		for post: String in layout.data.get("postes", {}):
			var at: Array = layout.data.postes[post]
			assert_true(_near(seen, Vector2(float(at[0]), float(at[1])), STEP * 4.0), "%s : poste %s %s" % [id, post, at])


func test_the_mossy_rock_is_solid() -> void:
	assert_true(MapLayout2D.load_place("foret_brumes").blocked(Vector2(370, 720)))

func test_stealth_start_exit_and_hideouts_can_be_reached() -> void:
	# Bug (chapitres 6 et 7) : la sortie et les cachettes du passage discret, posées en mètres du récit,
	# tombaient dans les roseaux de la peinture, hors de la zone de marche.
	for id in PLACES + PLACES_CH67:
		var path := "res://data/recit/discretion/%s.json" % id
		if not FileAccess.file_exists(path):
			continue
		var layout := MapLayout2D.load_place(id)
		var seen := _reach(layout)
		var source := StealthField2D.placed(DataFile.load_dict(path), layout)
		var depart: Array = source.depart
		assert_true(_near(seen, layout.to_px(Vector2(float(depart[0]), float(depart[1]))), STEP * 2.0), "%s : départ discret" % id)
		var exit_at: Array = source.sortie.position
		assert_true(_near(seen, layout.to_px(Vector2(float(exit_at[0]), float(exit_at[1]))), STEP * 2.0), "%s : sortie discrète" % id)
		for spot: Dictionary in source.cachettes:
			var at: Array = spot.position
			assert_true(_near(seen, layout.to_px(Vector2(float(at[0]), float(at[1]))), STEP * 2.0), "%s : cachette %s" % [id, spot.id])
