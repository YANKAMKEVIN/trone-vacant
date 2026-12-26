extends GutTest
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(unlocked: bool, room: String = "source_region") -> Place:
 var state := Boot.debug_state("chapitre3_region")
 state.place = room
 state.flags["ch3.etape"] = "fouille"
 state.flags["ch3.cour_traversee"] = true
 state.flags["deblocage.voie.vision"] = unlocked
 state.position = Vector3(-42.4, 0, -47) if room == "source_region" else Vector3(-9, 0, -9)
 state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_06_autel"), state.flags)
 return place

func _take(place: Place) -> ScenePerformance:
 ScenePerformance.play(place.story, "autel_vision")
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id == "autel_vision":
   child.set_process(false)
   return child
 return null

func test_the_vision_unlock_still_precedes_the_visual_and_original_narration() -> void:
 var steps := StoryCatalog.shared().scene("ch3_06_autel").steps
 var unlocked := -1
 var shown := -1
 var narration := -1
 for i in steps.size():
  if steps[i].get("pose", {}).get("deblocage.voie.vision", false): unlocked = i
  if steps[i].get("id", "") == "autel_vision": shown = i
  if str(steps[i].get("texte", "")).begins_with("(Sous ses yeux,"): narration = i
 assert_gt(shown, unlocked)
 assert_eq(narration, shown + 1)
 assert_eq(steps[narration].objet, "autel")
 var choices: Array = []
 for step: Dictionary in steps:
  if step.has("choix"): choices = step.choix
 assert_eq(choices.size(), 2)
 assert_true(choices[0].pose["ch3.montree"])
 assert_true(choices[1].pose["ch3.cachee"])

func test_no_glyph_exists_before_the_existing_vision_unlock() -> void:
 var place := await _place(false)
 var flags := place.state.flags.duplicate(true)
 var take := _take(place)
 take._apply(3.0)
 assert_true(take.objects.is_empty())
 assert_eq(place.state.flags, flags)
 place.free()

func test_three_subjective_glyphs_reveal_monotonically_without_changing_the_altar() -> void:
 var place := await _place(true)
 var altar := place.get_node("Salle/Batisses/autel") as Node3D
 var position := altar.transform
 var take := _take(place)
 var root: Node3D = take.objects.vision.node
 assert_eq(root.get_parent(), take)
 assert_eq(root.get_child_count(), 3)
 var previous := -1.0
 for at: float in [0, .3, 1, 1.8, 2.4, 4]:
  take._apply(at)
  var alpha := float(take.objects.vision.materials[0].get_shader_parameter("revelation"))
  assert_gte(alpha, previous)
  assert_lte(alpha, 1.0)
  previous = alpha
 assert_eq(previous, 1.0)
 assert_eq(altar.transform, position)
 assert_eq(take.find_children("GlyphesVision", "", false, false).size(), 1)
 assert_true(place.state.flags["deblocage.voie.vision"])
 place.free()

func test_reduced_motion_restores_static_glyphs_and_the_actual_insert() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place(true)
 var take := _take(place)
 assert_false(take.playing)
 assert_null(take.camera)
 for material: ShaderMaterial in take.objects.vision.materials:
  assert_eq(float(material.get_shader_parameter("revelation")), 1.0)
 var lens := DialogueLens.insert_pose(place, DialogueCut.shared(), "autel", place.player.position)
 var marker := take.get_node("Reperes/autel") as Marker3D
 assert_almost_eq(lens.vise, marker.global_position, Vector3.ONE * .001)
 assert_lt(marker.global_position.distance_to(place.get_node("Salle/Batisses/autel").global_position), 2.0)
 place.free()

func test_saved_tableau_restores_once_and_scene_end_removes_the_subjective_marks() -> void:
 var place := await _place(true)
 var take := _take(place)
 take.settle()
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(envelope.ok)
 place.state.flags = GameState.from_dict(envelope.payload).flags
 take.free()
 ScenePerformance.restore(place.story, "ch3_06_autel")
 await wait_process_frames(4)
 var restored: ScenePerformance
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id == "autel_vision": restored = child
 assert_not_null(restored)
 assert_false(restored.playing)
 assert_eq(restored.get_node("GlyphesVision").get_child_count(), 3)
 var root: WeakRef = weakref(restored.get_node("GlyphesVision"))
 place.story.scene_finished.emit("ch3_06_autel")
 await wait_process_frames(3)
 assert_null(root.get_ref())
 place.free()

func test_the_legacy_cour_keeps_its_original_altar_and_no_regional_effect() -> void:
 var place := await _place(true, "cour_novices")
 var flags := place.state.flags.duplicate(true)
 assert_null(_take(place))
 assert_eq(place.state.flags, flags)
 place.free()

func _luminance(color: Color) -> float:
 var linear := color.srgb_to_linear()
 return .2126 * linear.r + .7152 * linear.g + .0722 * linear.b

func test_each_fine_stroke_sits_on_its_own_dark_groove_for_daylight() -> void:
 var place := await _place(true)
 var take := _take(place)
 take._apply(4.0)
 var root: Node3D = take.objects.vision.node
 var spec: Dictionary = take.spec.objets.vision[0]
 assert_lte(float(spec.energie), 1.8, "la lisibilité ne vient pas d'une lumière plus forte")
 assert_eq(root.find_children("*", "Light3D", true, false).size(), 0, "aucune lumière ajoutée")
 for i in root.get_child_count():
  var stroke := root.get_child(i) as MeshInstance3D
  var groove := stroke.get_node("Sillon") as MeshInstance3D
  assert_eq(stroke.get_child_count(), 1, "un seul sillon par trait")
  assert_lte(float(spec.glyphes[i].epaisseur), .014, "le trait reste fin")
  var tint: Color = stroke.material_override.get_shader_parameter("teinte")
  var shade: Color = groove.material_override.get_shader_parameter("teinte")
  assert_true(tint.is_equal_approx(Color(str(spec.glyphes[i].couleur))), "turquoise et or d'origine")
  assert_gt((_luminance(tint) + .05) / (_luminance(shade) + .05), 4.5, "contraste du trait sur son sillon")
  assert_between(shade.a, .4, .7, "le sillon assombrit sans masquer la pierre")
  assert_lt(groove.position.z, 0.0, "le sillon est sous le trait")
  assert_between(Vector2(groove.position.x, groove.position.y).length(), .003, .012, "sillon décalé d'un côté : le trait se lit en creux")
  assert_lt(groove.material_override.render_priority, stroke.material_override.render_priority)
  var wide := groove.mesh.get_aabb().size
  var fine := stroke.mesh.get_aabb().size
  assert_gt(wide.x + wide.y, fine.x + fine.y, "le sillon déborde du trait")
  assert_lt(maxf(wide.x - fine.x, wide.y - fine.y), .04, "sans devenir un cartouche")
  assert_eq(float(groove.material_override.get_shader_parameter("revelation")), 1.0)
  assert_eq(float(groove.material_override.get_shader_parameter("energie")), 0.0)
 take._apply(0.0)
 for material: ShaderMaterial in take.objects.vision.materials:
  assert_eq(float(material.get_shader_parameter("revelation")), 0.0, "le sillon apparaît avec le trait")
 place.free()
