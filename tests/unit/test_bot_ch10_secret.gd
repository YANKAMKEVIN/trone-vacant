extends GutTest
## Le retrait de la Pierre change l’axe d’approche : toute la zone d’arrêt doit offrir le secret.
func test_secret_stop_remains_inside_its_real_trigger_from_any_approach() -> void:
 var leg:=BotJourney.load_journey("chapitre10_region").legs[4]
 var triggers: Array=DataFile.load_dict("res://data/recit/declencheurs/terres_region.json").declencheurs
 var secret: Dictionary={}
 for trigger: Dictionary in triggers:
  if trigger.id=="secret":secret=trigger
 assert_false(secret.is_empty())
 var center:=Vector2(secret.position[0],secret.position[1])
 # La pause qui suit celle de la Pierre, avant le premier feu.
 var point:=leg.waypoints[29]
 assert_gt(leg.holds[29],0.)
 assert_lte(point.distance_to(center)+leg.arrive_radius,float(secret.rayon),
  "la tolérance du trajet ne doit pas laisser le bot hors du rayon d’action")
 assert_has(leg.act_on,"secret")
 assert_has(BotJourney.load_journey("chapitre10_region").expect_flags,"secret.roi_10")
