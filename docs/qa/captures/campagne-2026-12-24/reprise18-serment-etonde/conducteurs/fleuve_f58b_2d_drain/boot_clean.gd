extends "res://game/deux_d/boot_2d.gd"
func start_place()->void:
 super.start_place()
 if bot==null:return
 remove_child(bot);bot.free()
 bot=load("res://build/fleuve_f58b_2d_drain/bot_clean.gd").new()
 bot.name="Bot2D";bot.setup(options.bot,self);add_child(bot)
