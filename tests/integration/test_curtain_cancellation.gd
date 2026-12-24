extends GutTest
## Changer de scène pendant le pré-affichage ne doit pas terminer le rideau après sa destruction.

func _leave(curtain: Curtain2D, done: Array) -> void:
	await curtain.leave()
	done[0] = true


func test_freeing_the_curtain_cancels_the_initial_frame_wait() -> void:
	for after_one_frame in [false, true]:
		var curtain := Curtain2D.create(self)
		var done := [false]
		_leave(curtain, done)
		if after_one_frame: await get_tree().process_frame
		curtain.free()
		await wait_process_frames(3)
		assert_false(done[0], "une scène quittée n'émet pas une fausse fin de transition")
