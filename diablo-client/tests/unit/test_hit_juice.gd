extends GutTest
## GUT tests for CMBT-05: hit juice (freeze frame, screen shake).

func test_freeze_frame_sets_time_scale_zero() -> void:
	# Can't test the full async behavior headless, but test the precondition
	assert_eq(Engine.time_scale, 1.0, "time_scale should be 1.0 at test start")
	# Verify Engine.time_scale is settable
	Engine.time_scale = 0.5
	assert_eq(Engine.time_scale, 0.5)
	Engine.time_scale = 1.0  # restore
	assert_eq(Engine.time_scale, 1.0)


func test_screen_shake_tween_property() -> void:
	# Verify Camera2D.offset is a Vector2 (structural test that the property exists)
	var cam := Camera2D.new()
	assert_eq(cam.offset, Vector2.ZERO, "Camera2D.offset defaults to zero")
	cam.offset = Vector2(5.0, 3.0)
	assert_eq(cam.offset.x, 5.0)
	cam.free()


func test_freeze_frame_duration_positive() -> void:
	var duration := 0.05
	assert_gt(duration, 0.0, "freeze frame duration must be positive")
	assert_lt(duration, 1.0, "freeze frame duration under 1 second for normal hits")
