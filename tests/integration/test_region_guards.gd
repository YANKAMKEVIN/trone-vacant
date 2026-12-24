extends GutTest
## Un groupe qui garde un chemin s'y tient vraiment : on ne le frôle pas sans le voir. Trouvé par les bots dans la forêt (traqueurs)
## et sur la crête des Collines (porteurs de foudre). Le milieu du groupe n'est pas le centre du terrain de combat.

const STARTS := {"foret_region": "chapitre8_region", "collines_region": "chapitre7_region", "fleuve_region": "chapitre9_region",
	"terres_region": "chapitre10_region", "lacs_region": "chapitre6_region"}


func test_guards_stand_on_the_way() -> void:
	for region: String in STARTS:
		var place := Place.create(Boot.debug_state(STARTS[region]))
		add_child_autofree(place)
		var field: EncounterField = place.get_node("Rencontres")
		var road: PackedVector2Array = BotRoute.load_route(region).waypoints
		for entry: Dictionary in field._entries:
			if bool(entry.get("sur_demande", false)) or str(entry.id).begins_with("reg_"):
				continue
			var g := field._post(entry)
			var at: Vector2 = (g.watch as EncounterWatch).position
			var near := INF
			var way := Vector2.ZERO
			for i in range(1, road.size()):
				var p := Geometry2D.get_closest_point_to_segment(at, road[i - 1], road[i])
				if p.distance_to(at) < near:
					near = p.distance_to(at)
					way = p
			assert_lt(near, 1.3, "%s : %s se tient en %s, le chemin passe en %s" % [region, entry.id, at, way])
			for figure: Node3D in g.figures:
				figure.queue_free()
		place.free()
