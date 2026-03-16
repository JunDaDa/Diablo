extends Node
# Global game state and juice utilities

var _camera: Camera2D = null


func register_camera(cam: Camera2D) -> void:
	_camera = cam


func get_camera() -> Camera2D:
	return _camera


func freeze_frame(duration: float = 0.05) -> void:
	Engine.time_scale = 0.0
	# process_always=true is MANDATORY — without it the timer never fires when time_scale=0
	# and the game freeze becomes permanent
	await get_tree().create_timer(duration, true).timeout
	Engine.time_scale = 1.0


func screen_shake(camera: Camera2D, magnitude: float = 8.0, duration: float = 0.15) -> void:
	var tween := create_tween()
	var steps := 6
	for i in steps:
		var offset := Vector2(
			randf_range(-magnitude, magnitude),
			randf_range(-magnitude, magnitude)
		)
		tween.tween_property(camera, "offset", offset, duration / steps)
	tween.tween_property(camera, "offset", Vector2.ZERO, duration / steps)
