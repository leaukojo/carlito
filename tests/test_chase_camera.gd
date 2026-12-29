extends GdUnitTestSuite
## Measure the orbit from the target origin. Snap removes follow smoothing from the check.

class TallTarget:
	extends Node3D

	func get_camera_framing() -> Dictionary:
		return {"top_height": 60.0}


func _camera() -> ChaseCamera:
	var target: Node3D = auto_free(Node3D.new())
	add_child(target)
	var camera: ChaseCamera = auto_free(ChaseCamera.new())
	camera.target = target
	camera.collision_mask = 0
	add_child(camera)
	camera.set_process(false)
	return camera


func _pitch(camera: ChaseCamera) -> float:
	camera.snap()
	return rad_to_deg(asin(camera.position.normalized().y))


func test_first_reverse_input_leaves_both_pitch_limits_in_each_orbit_view() -> void:
	var camera := _camera()
	for view in [ChaseCamera.Mode.CHASE, ChaseCamera.Mode.ISO, ChaseCamera.Mode.TOP]:
		camera.mode = view
		camera.recenter()
		var start := _pitch(camera)
		for direction: float in [-1.0, 1.0]:
			var step := Vector2(0.0, direction * 1.5)
			for i in 60:
				camera.orbit(step)
			var limit := 3.0 if direction < 0.0 else 85.0
			assert_float(_pitch(camera)).is_equal_approx(limit, 0.001)
			camera.orbit(-step)
			assert_float(_pitch(camera)).is_equal_approx(limit - step.y, 0.001)
			camera.recenter()
			assert_float(_pitch(camera)).is_equal_approx(start, 0.001)


func test_top_reversal_uses_the_current_zoom_and_target_height() -> void:
	var camera := _camera()
	camera.mode = ChaseCamera.Mode.TOP
	camera.orbit(Vector2(0.0, 90.0))
	camera.zoom(-3.0)
	assert_float(_pitch(camera)).is_equal_approx(85.0, 0.001)
	camera.orbit(Vector2(0.0, -1.5))
	assert_float(_pitch(camera)).is_equal_approx(83.5, 0.001)
	var tall: TallTarget = auto_free(TallTarget.new())
	add_child(tall)
	camera.target = tall
	assert_float(_pitch(camera)).is_equal_approx(85.0, 0.001)
	camera.orbit(Vector2(0.0, -1.5))
	assert_float(_pitch(camera)).is_equal_approx(83.5, 0.001)
