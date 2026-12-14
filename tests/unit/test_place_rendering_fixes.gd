extends GutTest
## Défauts de rendu trouvés en comparant les lieux à leurs images cibles.


func test_far_silhouettes_read_their_colours_as_srgb() -> void:
	# Lues en linéaire, les montagnes lointaines sortaient presque blanches, même la nuit.
	assert_true(FarScenery.silhouette_material().vertex_color_is_srgb)


func test_closed_rooms_of_the_spring_are_indoors() -> void:
	# La chambre d'Aya passait pour un lieu en plein air : lucioles géantes dans la pièce.
	for id in ["chambre_aya", "maison_soins"]:
		var conditions := PlaceClimate.conditions(ClimateCatalog.shared(),
			RoomLayout.load_place(id).data.get("climat", {}))
		assert_true(conditions.interieur, id)


func test_the_night_lowers_the_far_scenery_of_the_mountains() -> void:
	var spec: Dictionary = FarLayout.for_place(
		RoomLayout.load_place("sentier_brumes").data).region.get("lumiere", {})
	assert_lt(float((spec.get("moments", {}) as Dictionary).get("nuit", 1.0)), 1.0)
