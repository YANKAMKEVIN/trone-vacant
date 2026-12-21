extends GutTest
## Point 73 : les chiffres flottants ne s'accumulent pas.

func _layer_with(owners: Array) -> Control:
	var layer := Control.new()
	add_child_autofree(layer)
	for uid: String in owners:
		var l := Label.new()
		l.set_meta(BattleFloatCap.OWNER, uid)
		layer.add_child(l)
	return layer

func test_a_fighter_keeps_at_most_its_quota() -> void:
	var per := int(BattleFloatCap.settings().get("par_combattant", 3))
	var owners := []
	for i in per:
		owners.append("kame")
	var layer := _layer_with(owners)
	var gone := BattleFloatCap.trim(layer, "kame")
	assert_eq(gone, ["kame"] as Array[String], "le plus ancien s'efface")
	assert_true(bool(layer.get_child(0).get_meta(BattleFloatCap.RETIRED, false)))
	assert_eq(BattleFloatCap.live(layer).size(), per - 1)

func test_others_are_left_alone_under_the_quota() -> void:
	var layer := _layer_with(["garde#1", "garde#2"])
	assert_true(BattleFloatCap.trim(layer, "kame").is_empty())
	assert_eq(BattleFloatCap.live(layer).size(), 2)

func test_screen_total_is_capped() -> void:
	var total := int(BattleFloatCap.settings().get("total", 8))
	var owners := []
	for i in total:
		owners.append("garde#%d" % i)
	var layer := _layer_with(owners)
	var gone := BattleFloatCap.trim(layer, "kame")
	assert_eq(gone.size(), 1)
	assert_eq(gone[0], "garde#0", "le plus ancien de l'écran part")

func test_retired_labels_fade_out() -> void:
	var owners := []
	for i in 3:
		owners.append("kame")
	var layer := _layer_with(owners)
	BattleFloatCap.trim(layer, "kame")
	await wait_seconds(0.3)
	assert_almost_eq((layer.get_child(0) as Label).modulate.a, 0.0, 0.01)
