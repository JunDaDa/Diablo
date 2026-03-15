class_name Player
extends CharacterBody2D

const WOBBLE_SHADER := preload("res://src/shaders/wobble.gdshader")
const FLASH_SHADER := preload("res://src/shaders/hit_flash.gdshader")
const SPEED := 200.0

@onready var _sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")
	# Apply wobble shader — instance uniform approach (one material, per-node speed)
	var wobble_mat := ShaderMaterial.new()
	wobble_mat.shader = WOBBLE_SHADER
	_sprite.material = wobble_mat
	# Randomize speed per entity like Brotato's randf_range approach (LOCKED decision)
	_sprite.set_instance_shader_parameter("wobble_speed", randf_range(0.8, 2.5))
	_sprite.set_instance_shader_parameter("amplitude", 5.0)
	_sprite.set_instance_shader_parameter("squash_amount", 0.15)


func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * SPEED
	move_and_slide()

func take_damage(amount: int) -> void:
	Events.damage_dealt.emit(self, amount)
	_flash_hit()

func _flash_hit() -> void:
	# Apply hit flash shader (separate material from wobble — flash is transient)
	var flash_mat := ShaderMaterial.new()
	flash_mat.shader = FLASH_SHADER
	_sprite.material = flash_mat
	flash_mat.set_shader_parameter("flash_modifier", 1.0)
	var tween := create_tween()
	tween.tween_method(
		func(v: float) -> void: flash_mat.set_shader_parameter("flash_modifier", v),
		1.0, 0.0, 0.12
	)
	# Restore wobble shader after flash completes
	tween.tween_callback(func() -> void:
		var wobble_mat := ShaderMaterial.new()
		wobble_mat.shader = WOBBLE_SHADER
		_sprite.material = wobble_mat
		_sprite.set_instance_shader_parameter("wobble_speed", randf_range(0.8, 2.5))
		_sprite.set_instance_shader_parameter("amplitude", 5.0)
		_sprite.set_instance_shader_parameter("squash_amount", 0.15)
	)
