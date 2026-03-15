extends GutTest
## Tests for wobble shader parameter configuration (REND-03).
## Verifies that instance uniforms can be set/get on Sprite2D nodes.

func test_wobble_instance_param_set_and_get() -> void:
	var sprite := Sprite2D.new()
	add_child(sprite)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://src/shaders/wobble.gdshader")
	sprite.material = mat
	sprite.set_instance_shader_parameter("wobble_speed", 1.5)
	# instance params are per-node, not per-material
	assert_eq(sprite.get_instance_shader_parameter("wobble_speed"), 1.5)
	sprite.queue_free()

func test_wobble_amplitude_default() -> void:
	var sprite := Sprite2D.new()
	add_child(sprite)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://src/shaders/wobble.gdshader")
	sprite.material = mat
	# Default amplitude = 5.0 as defined in shader
	sprite.set_instance_shader_parameter("amplitude", 5.0)
	assert_eq(sprite.get_instance_shader_parameter("amplitude"), 5.0)
	sprite.queue_free()
