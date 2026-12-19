extends GutTest
## Le récit peut déjà montrer une réplique avant le premier sondage du banc.

class FakeBoot extends Node:
	var place: Place
	var bot: Node
	var driver: Node


func test_both_capture_runners_keep_a_line_that_is_already_on_screen() -> void:
	for name: String in ["qa_parcours_impl.gd", "qa3d_parcours_impl.gd"]:
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_physics_frames(2)
		place.story.play("essai_cache_cache")
		var boot := FakeBoot.new()
		autofree(boot)
		boot.place = place
		boot.bot = Node.new()
		autofree(boot.bot)
		boot.driver = boot.bot
		var helper := load("res://tools/qa/" + name).new() as RefCounted
		helper.set("_tree", get_tree())
		helper.set("_bot", boot.bot)
		helper.set("_dialogues", true)
		helper.set("_without_images", true)
		helper.set("_journal", FileAccess.open("user://qa_premiere_replique.log", FileAccess.WRITE))
		helper.call("_poll", boot)
		var pending: Dictionary = helper.get("_pending")
		assert_eq(pending.get("story"), place.story, name + " garde la réplique présente")
		assert_eq(str(pending.get("who", "")), "alma")
		assert_eq(boot.bot.process_mode, Node.PROCESS_MODE_DISABLED, "le bot ne la consomme pas")
		helper.set("_pending", {})
		helper.call("_poll", boot)
		assert_true((helper.get("_pending") as Dictionary).is_empty(), "aucun doublon à chaque sondage")


func test_a_new_place_stops_the_bot_before_the_next_poll() -> void:
	for name: String in ["qa_parcours_impl.gd", "qa3d_parcours_impl.gd"]:
		var helper := load("res://tools/qa/" + name).new() as RefCounted
		var bot: Node = Bot2D.new() if name == "qa_parcours_impl.gd" else BotDriver.new()
		autofree(bot)
		helper.set("_dialogues", true)
		helper.call("_on_added", bot)
		assert_eq(bot.process_mode, Node.PROCESS_MODE_DISABLED, "pas de toucher avant le raccord")
		var place := Place.new()
		autofree(place)
		bot.process_mode = Node.PROCESS_MODE_INHERIT
		helper.call("_on_added", place)
		assert_true(helper.get("_waiting_place"))
		assert_eq(bot.process_mode, Node.PROCESS_MODE_DISABLED, "le voyage attend le raccord du récit")


func test_the_arrival_prepares_autoplay_before_the_first_dialogue_can_start_a_fight() -> void:
	for name: String in ["qa_parcours_impl.gd", "qa3d_parcours_impl.gd"]:
		var helper := load("res://tools/qa/" + name).new() as RefCounted
		var place: Node = Place2D.new() if name == "qa_parcours_impl.gd" else Place.new()
		autofree(place)
		var field: Node = EncounterField2D.new() if name == "qa_parcours_impl.gd" else EncounterField.new()
		field.name = "Rencontres"
		field.set("bot_defense", "esquive")
		place.add_child(field)
		helper.call("_prepare_field", place)
		assert_true(field.get("autoplay"), "aucun combat ne reste en attente d'une personne")
		assert_eq(str(field.get("bot_defense")), "parade" if field is EncounterField2D else "esquive")
