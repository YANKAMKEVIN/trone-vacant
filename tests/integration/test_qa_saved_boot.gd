extends GutTest

const BOT = preload("res://tools/qa/session_bot.gd")


func after_each() -> void:
	Saves.open("partie")
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func test_boot_reopens_actual_qa_save_instead_of_resetting_to_bot_start() -> void:
	var slot := "qa_session_contract_%d" % Time.get_ticks_usec()
	var state := Boot.debug_state("prologue")
	state.flags["qa.temoin_reprise"] = 731
	state.flags["allegeance.ndeye"] = 16
	Saves.open(slot)
	Saves.reset(state)
	assert_eq(Saves.save_now(), OK)
	var boot := (load("res://game/boot/boot.tscn") as PackedScene).instantiate()
	boot.slot_override = slot
	boot.options_override = BOT.resume_options(PackedStringArray(["--bot=prologue"]))
	boot.child_entered_tree.connect(func(node: Node) -> void:
		if node is BotDriver: node.set_physics_process(false))
	add_child_autofree(boot)
	await wait_physics_frames(5)
	assert_eq(int(Saves.state.flags.get("qa.temoin_reprise", 0)), 731)
	assert_eq(int(Saves.state.flags.get("allegeance.ndeye", 0)), 16)
	assert_eq(boot.options.debug_start, "")
	assert_eq(Saves.slot, slot)
	boot.free()
	for suffix in [".json", ".json.bak", ".json.tmp"]:
		var file: String = "user://" + slot + str(suffix)
		if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
