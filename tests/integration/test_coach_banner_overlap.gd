extends GutTest
## L’aide des Serments reste lisible près du menu lorsque la notification de recrutement arrive.
var names: Dictionary
var language: String
var aids: bool

func before_each() -> void:
 names = HeroNames.flags
 language = I18n.language()
 aids = Settings.values.switch("aides")
 Settings.values.switches["aides"] = true

func after_each() -> void:
 HeroNames.flags = names
 I18n.set_language(language)
 Settings.values.switches["aides"] = aids

func _world(two_d: bool, viewport: SubViewport) -> Node:
 var state := GameState.new()
 state.place = "appartements_aube"
 state.flags["serments.ouverts"] = true
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))] = true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var world: Node = Place2D.create(state) if two_d else Place.create(state)
 viewport.add_child(world)
 world.set_process(false)
 world.set_physics_process(false)
 world.story.set_process(false)
 world.story.set_physics_process(false)
 world.coach.set_process(false)
 if two_d: world.hero.set_physics_process(false)
 else: world.player.set_physics_process(false)
 await wait_process_frames(6)
 if world.story.runner != null:world.story._end(false)
 var menu := MenuLayer.create(world)
 viewport.add_child(menu)
 world.coach._find_menu()
 return world

func test_real_2d_and_3d_hints_clear_the_banner_in_french_and_english() -> void:
 for two_d in [false,true]:
  for lang in ["fr","en"]:
   I18n.set_language(lang)
   var viewport := SubViewport.new()
   viewport.size = Vector2i(1170,540)
   add_child_autofree(viewport)
   var world := await _world(two_d,viewport)
   var layer := world.coach as CoachLayer
   var banner := world.story.banner as StoryBanner
   banner.set_process(false)
   banner._show({"texte":I18n.shown("Serments : les Hautes Terres entrent dans tes Chroniques"),"ton":"progres"})
   layer.coach.current = "allegeance"
   var hint := layer.coach.hint("allegeance")
   layer.view.present(hint,layer.anchor_rect("menu"))
   for screen: Vector2i in [Vector2i(1170,540),Vector2i(960,540),Vector2i(1920,540),Vector2i(1920,1080),Vector2i(2340,1080)]:
    viewport.size = screen
    await wait_process_frames(5)
    banner.current.position.y = UiTokens.size("marge_ecran")
    layer._process(0.0)
    await wait_process_frames(2)
    var info := banner.current.get_global_rect()
    var help := layer.view.bubble.get_global_rect()
    assert_true(layer.view.is_showing(),"l’aide demeure affichée")
    assert_false(info.intersects(help),str(two_d)+"/"+lang+"/"+str(screen)+": aucun texte superposé")
    assert_true(layer.view.get_viewport_rect().encloses(help),"la bulle reste dans l’écran")
    assert_eq(layer.view.label.text,CoachHint.text_for(hint),"phrase complète conservée")
    assert_false(bool(world.state.flags.get("aide.allegeance",false)),"déplacer l’aide ne l’acquiert pas")
   layer._on_entry_opened("serments")
   layer._process(0.0)
   assert_true(bool(world.state.flags.get("aide.allegeance",false)),"le vrai écran des Serments l’acquiert toujours")
   viewport.free()
