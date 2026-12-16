extends GutTest
## Plusieurs déclencheurs ne lisent pas simultanément le viewport ni la même réplique.

class Capture extends "res://tools/qa/qa3d_parcours_impl.gd":
	var active: int = 0
	var peak: int = 0
	func _render_image() -> Image:
		active += 1
		peak = maxi(peak, active)
		await _tree.process_frame
		await _tree.process_frame
		active -= 1
		var image := Image.create(32, 32, false, Image.FORMAT_RGB8)
		image.fill(Color.WHITE)
		return image


class Capture2D extends "res://tools/qa/qa_parcours_impl.gd":
	var active: int = 0
	var peak: int = 0
	func _render_image() -> Image:
		active += 1
		peak = maxi(peak, active)
		await _tree.process_frame
		await _tree.process_frame
		active -= 1
		var image := Image.create(32, 32, false, Image.FORMAT_RGB8)
		image.fill(Color.WHITE)
		return image


func _request(impl: RefCounted, tag: String, done: Array[String]) -> void:
	await impl._shot(tag)
	done.append(tag)


func _check_capture(impl: RefCounted) -> void:
	impl.set("_tree", get_tree())
	var folder := "res://build/test_qa_serial_%d" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(folder)
	impl.set("_dir", folder)
	var done: Array[String] = []
	_request(impl, "lieu", done)
	_request(impl, "replique", done)
	_request(impl, "combat", done)
	for frame in 10:
		await get_tree().process_frame
	assert_eq(done, ["lieu", "replique", "combat"] as Array[String])
	assert_eq(impl.peak, 1, "une seule lecture du viewport à la fois")
	assert_eq(int(impl.get("_n")), 3)
	for name in ["000_lieu.png", "001_replique.png", "002_combat.png"]:
		assert_true(FileAccess.file_exists(folder + "/" + name))


func test_3d_snapshots_are_serial_and_each_caller_waits_for_its_own_image() -> void:
	await _check_capture(Capture.new())


func test_2d_snapshots_finish_drawing_before_the_caller_can_advance() -> void:
	await _check_capture(Capture2D.new())
