class_name Enemy
extends CharacterBody2D

const WOBBLE_SHADER := preload("res://src/shaders/wobble.gdshader")
const FLASH_SHADER := preload("res://src/shaders/hit_flash.gdshader")

@onready var _sprite: Sprite2D = $Sprite2D

# Health and death state
var max_health: int = 50
var current_health: int = 50
var is_dead: bool = false

# Flash tween tracking — kill before reassign to prevent callback pile-up under rapid hits
var _flash_tween: Tween = null

# Wobble speed stored per-instance so the flash-restore callback can reapply it
var _wobble_speed: float = 0.0

func _ready() -> void:
	add_to_group("enemies")
	# Apply wobble shader — instance uniform approach (one material, per-node speed)
	var wobble_mat := ShaderMaterial.new()
	wobble_mat.shader = WOBBLE_SHADER
	_sprite.material = wobble_mat
	# Randomize speed per entity like Brotato's randf_range approach (LOCKED decision)
	_wobble_speed = randf_range(0.8, 2.5)
	_sprite.set_instance_shader_parameter("wobble_speed", _wobble_speed)
	_sprite.set_instance_shader_parameter("amplitude", 5.0)
	_sprite.set_instance_shader_parameter("squash_amount", 0.15)

func _physics_process(_delta: float) -> void:
	move_and_slide()
	# Flip sprite based on movement direction — enemy is stationary in Phase 2, included for symmetry
	if velocity.x != 0:
		_sprite.flip_h = velocity.x < 0

func take_damage(amount: int, source: Node2D = null) -> void:
	if is_dead:
		return
	current_health -= amount
	Events.damage_dealt.emit(self, amount)
	_flash_hit()
	if current_health <= 0:
		_die()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	Events.enemy_died.emit(self)
	queue_free()

func _flash_hit() -> void:
	# Kill existing tween to prevent stacking flash callbacks under rapid hits
	if _flash_tween != null:
		_flash_tween.kill()
	# Apply hit flash shader (separate material from wobble — flash is transient)
	var flash_mat := ShaderMaterial.new()
	flash_mat.shader = FLASH_SHADER
	_sprite.material = flash_mat
	flash_mat.set_shader_parameter("flash_modifier", 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_method(
		func(v: float) -> void: flash_mat.set_shader_parameter("flash_modifier", v),
		1.0, 0.0, 0.12
	)
	# Restore wobble shader after flash completes — reuse stored _wobble_speed (no re-randomize)
	_flash_tween.tween_callback(func() -> void:
		var wobble_mat := ShaderMaterial.new()
		wobble_mat.shader = WOBBLE_SHADER
		_sprite.material = wobble_mat
		_sprite.set_instance_shader_parameter("wobble_speed", _wobble_speed)
		_sprite.set_instance_shader_parameter("amplitude", 5.0)
		_sprite.set_instance_shader_parameter("squash_amount", 0.15)
	)
