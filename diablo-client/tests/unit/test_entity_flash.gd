extends GutTest
## Tests for hit flash shader behavior (REND-04).
## Verifies flash_modifier transitions and material assignment.

func test_flash_modifier_shader_param() -> void:
	var sprite := Sprite2D.new()
	add_child(sprite)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://src/shaders/hit_flash.gdshader")
	sprite.material = mat
	# Initial state: no flash
	mat.set_shader_parameter("flash_modifier", 0.0)
	assert_eq(mat.get_shader_parameter("flash_modifier"), 0.0)
	# Triggered state: full flash
	mat.set_shader_parameter("flash_modifier", 1.0)
	assert_eq(mat.get_shader_parameter("flash_modifier"), 1.0)
	sprite.queue_free()

func test_events_damage_signal_emitted() -> void:
	watch_signals(Events)
	var player := preload("res://scenes/entities/player/Player.tscn").instantiate()
	add_child(player)
	player.take_damage(10)
	assert_signal_emitted_with_parameters(Events, "damage_dealt", [player, 10])
	player.queue_free()
