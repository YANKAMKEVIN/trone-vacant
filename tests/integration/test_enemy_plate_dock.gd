extends GutTest
## Les vrais panneaux, pas seulement leurs rectangles minimaux, doivent rester séparés.
class ProjectedStage extends BattleStage:
	var anchors: Dictionary = {}
	func head_on_screen(uid: String, _lift: float = 0.35) -> Vector2:
		return anchors[uid]

var _language: String


func before_each() -> void:
	_language = I18n.language()


func after_each() -> void:
	I18n.set_language(_language)


func test_wrapped_group_labels_do_not_overlap_after_their_content_shrinks() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var battle := Battle.create(BattleCatalog.shared(), "ch1_eclaireurs_3", 17)
		var root := Control.new()
		root.size = Vector2(1920, 1080)
		add_child_autofree(root)
		var stage := ProjectedStage.new()
		root.add_child(stage)
		var banner := Label.new()
		root.add_child(banner)
		banner.hide()
		var plates := {}
		for c: Combatant in battle.side_of(Combatant.ENEMY):
			var plate := EnemyPlate.new(c, battle.catalog, true)
			root.add_child(plate)
			plates[c.uid] = plate
			stage.anchors[c.uid] = Vector2(1100 + plates.size() * 35, 430)
			plate.refresh(c, ["feu", "vent"], false)
			plate.show_preview(0.2, "Réaction de défense et avantage")
		await wait_process_frames(4)
		for frame in 4:
			PlateDock.place(stage, battle, plates, Rect2(0, 100, 1920, 1080), banner)
			await wait_process_frames(1)
			_check_visible_rectangles(plates, lang)
		for c: Combatant in battle.side_of(Combatant.ENEMY):
			(plates[c.uid] as EnemyPlate).show_preview(0.0, "")
			(plates[c.uid] as EnemyPlate).refresh(c, [], false)
		for frame in 4:
			PlateDock.place(stage, battle, plates, Rect2(0, 100, 1920, 1080), banner)
			await wait_process_frames(1)
			_check_visible_rectangles(plates, lang)
		var values := plates.values()
		for i in values.size():
			var panel: PanelContainer = values[i].card
			assert_gte((values[i] as EnemyPlate).card_rect().size.y, panel.size.y,
				"le rectangle de placement couvre le panneau réellement dessiné")
			for j in range(i):
				assert_false(panel.get_global_rect().intersects(values[j].card.get_global_rect()), lang)
		root.free()


func _check_visible_rectangles(plates: Dictionary, language: String) -> void:
	var values := plates.values()
	for i in values.size():
		for j in range(i):
			assert_false(values[i].card.get_global_rect().intersects(values[j].card.get_global_rect()),
				"pas de chevauchement pendant le changement de largeur : " + language)
