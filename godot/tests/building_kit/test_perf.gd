extends "res://tests/building_kit/pk_test_case.gd"
## Load tests: 1 000 and 5 000 pieces placed, previewed, saved and loaded. The times are
## printed (see the README); the limits below are generous so slow machines still pass.


func _grid_of_foundations(builder: PKBuilder, count: int) -> float:
	var side := ceili(sqrt(float(count)))
	var started := Time.get_ticks_usec()
	var placed := 0
	for z in side:
		for x in side:
			if placed >= count:
				break
			var placement := PKPlacement.make(piece(builder, &"foundation"), Vector3(x * 2 + 1, 0, z * 2 + 1))
			placement.cell_size = builder.grid.cell_size
			placement.on_grid = true
			placement.cell = Vector3i(x, 0, z)
			if builder.place(placement).ok:
				placed += 1
	assert_eq(placed, count, "every foundation placed")
	return (Time.get_ticks_usec() - started) / 1000.0


func _measure(count: int) -> Dictionary:
	var builder := survival_builder()
	builder.undo_limit = 8
	var place_ms := _grid_of_foundations(builder, count)
	# A wall on every tenth foundation (sockets and supports in a big layout).
	var started := Time.get_ticks_usec()
	var walls := 0
	for placement in builder.layout.get_all():
		if placement.uid % 10 == 0:
			if builder.place_at(piece(builder, &"wall"), placement.to_world(Vector3(0, 0.4, 0.95)), 0.0, false, Vector3.UP, placement.uid).ok:
				walls += 1
	var walls_ms := (Time.get_ticks_usec() - started) / 1000.0
	# What the cursor costs each frame: a preview in the middle of the layout.
	var middle := Vector3(sqrt(float(count)), 0.4, sqrt(float(count)))
	started = Time.get_ticks_usec()
	for i in 100:
		builder.preview(piece(builder, &"wall"), PKAim.at(middle + Vector3(i % 7, 0, 0.9), Vector3.UP, 1))
	var preview_ms := (Time.get_ticks_usec() - started) / 1000.0 / 100.0
	started = Time.get_ticks_usec()
	var text := builder.to_json()
	var save_ms := (Time.get_ticks_usec() - started) / 1000.0
	var loaded := survival_builder()
	started = Time.get_ticks_usec()
	var result := loaded.load_json(text)
	var load_ms := (Time.get_ticks_usec() - started) / 1000.0
	assert_true(result.ok)
	assert_eq(loaded.layout.size(), count + walls)
	started = Time.get_ticks_usec()
	builder.remove(1)
	var remove_ms := (Time.get_ticks_usec() - started) / 1000.0
	var numbers := {"pieces": count + walls, "place_ms": place_ms, "walls_ms": walls_ms, "preview_ms": preview_ms,
		"save_ms": save_ms, "load_ms": load_ms, "remove_ms": remove_ms}
	print("    perf %d pieces: place %.0f ms (%.3f ms each), %d walls %.0f ms, preview %.3f ms, save %.0f ms, load %.0f ms, demolish %.2f ms" % [
		numbers.pieces, place_ms, place_ms / count, walls, walls_ms, preview_ms, save_ms, load_ms, remove_ms])
	return numbers


func test_load_1000() -> void:
	var numbers := _measure(1000)
	assert_true(numbers.preview_ms < 5.0, "a preview stays well under a frame (%.3f ms)" % numbers.preview_ms)
	assert_true(numbers.load_ms < 3000.0, "load time %.0f ms" % numbers.load_ms)


func test_load_5000() -> void:
	var numbers := _measure(5000)
	assert_true(numbers.preview_ms < 5.0, "a preview does not grow with the layout (%.3f ms)" % numbers.preview_ms)
	assert_true(numbers.place_ms / 5000.0 < 2.0, "placing stays cheap (%.3f ms each)" % (numbers.place_ms / 5000.0))
	assert_true(numbers.remove_ms < 50.0, "demolishing uses the support index (%.2f ms)" % numbers.remove_ms)
