class_name Player
extends CharacterBody2D

const WOBBLE_SHADER := preload("res://src/shaders/wobble.gdshader")
const FLASH_SHADER := preload("res://src/shaders/hit_flash.gdshader")
const MELEE_WEAPON_SCENE := preload("res://scenes/weapons/MeleeWeapon.tscn")
const ATTACK_RANGE := 80.0

@export var character_class: CharacterClass = null

var current_target: Node2D = null

var _max_health: int = 100
var _current_health: int = 100
var _move_speed: float = 200.0

# Skill auto-cast system
var skills: Array[SkillData] = []
var _skill_cooldowns: Array[float] = []
var _damage_multiplier: float = 1.0

# Flash tween tracking — kill before reassign to prevent callback pile-up under rapid hits
var _flash_tween: Tween = null

# Wobble speed stored per-instance so the flash-restore callback can reapply it
var _wobble_speed: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")
	# Register Camera2D with Game autoload so screen_shake can reference it
	Game.register_camera($Camera2D)
	# Load stats from CharacterClass resource if assigned in the editor
	if character_class != null:
		_max_health = character_class.base_health
		_current_health = _max_health
		_move_speed = character_class.base_speed
		# Load skills — initialize cooldowns to full value (no first-frame cast)
		skills = character_class.skills.duplicate()
		_skill_cooldowns.resize(skills.size())
		for i in skills.size():
			_skill_cooldowns[i] = skills[i].cooldown
	# Apply wobble shader — instance uniform approach (one material, per-node speed)
	var wobble_mat := ShaderMaterial.new()
	wobble_mat.shader = WOBBLE_SHADER
	_sprite.material = wobble_mat
	# Store speed for flash-restore callback (not re-randomized on each restore)
	_wobble_speed = randf_range(0.8, 2.5)
	_sprite.set_instance_shader_parameter("wobble_speed", _wobble_speed)
	_sprite.set_instance_shader_parameter("amplitude", 5.0)
	_sprite.set_instance_shader_parameter("squash_amount", 0.15)
	# Instantiate melee weapon — player owns its weapon
	var weapon := MELEE_WEAPON_SCENE.instantiate()
	add_child(weapon)
	weapon._owner_entity = self


func _physics_process(delta: float) -> void:
	_update_target()
	if current_target != null and is_instance_valid(current_target):
		var dist := global_position.distance_to(current_target.global_position)
		if dist > ATTACK_RANGE:
			velocity = (current_target.global_position - global_position).normalized() * _move_speed
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	# Flip sprite based on movement direction
	if velocity.x != 0:
		_sprite.flip_h = velocity.x < 0
	_process_skills(delta)


func _update_target() -> void:
	# Invalidate cached target if it was freed or is dead
	if current_target != null:
		var enemy := current_target as Enemy
		if not is_instance_valid(current_target) or (enemy != null and enemy.is_dead):
			current_target = null
	# Cache hit — don't search every frame
	if current_target != null:
		return
	# Search for nearest valid enemy
	var best_target: Node2D = null
	var best_dist_sq := INF
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node):
			continue
		var enemy := node as Enemy
		if enemy != null and enemy.is_dead:
			continue
		var dist_sq := global_position.distance_squared_to(node.global_position)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best_target = node
	current_target = best_target


func _process_skills(delta: float) -> void:
	if current_target == null or not is_instance_valid(current_target):
		return
	for i in skills.size():
		_skill_cooldowns[i] = max(0.0, _skill_cooldowns[i] - delta)
		if _skill_cooldowns[i] <= 0.0:
			_cast_skill(i)
			_skill_cooldowns[i] = skills[i].cooldown


func _cast_skill(index: int) -> void:
	var skill: SkillData = skills[index]
	Events.skill_cast.emit(self, skill)
	match skill.effect_type:
		SkillData.EffectType.DAMAGE_AOE:
			_apply_aoe_damage(skill)
		SkillData.EffectType.SELF_BUFF:
			_apply_self_buff(skill)


func _apply_aoe_damage(skill: SkillData) -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.get("is_dead"):
			continue
		if global_position.distance_to(e.global_position) <= skill.radius:
			e.take_damage(int(skill.damage * _damage_multiplier), self)


func _apply_self_buff(skill: SkillData) -> void:
	_damage_multiplier = 1.5
	# process_always=false: buff pauses during freeze frames (gameplay duration, not real-time)
	var restore_timer := get_tree().create_timer(skill.duration, false)
	restore_timer.timeout.connect(func() -> void: _damage_multiplier = 1.0)


func take_damage(amount: int, source: Node2D = null) -> void:
	if _current_health <= 0:
		return
	_current_health -= amount
	if _current_health < 0:
		_current_health = 0
	Events.damage_dealt.emit(self, amount)
	_flash_hit()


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
	# Restore wobble shader after flash — reuse stored _wobble_speed (no re-randomize)
	_flash_tween.tween_callback(func() -> void:
		var wobble_mat := ShaderMaterial.new()
		wobble_mat.shader = WOBBLE_SHADER
		_sprite.material = wobble_mat
		_sprite.set_instance_shader_parameter("wobble_speed", _wobble_speed)
		_sprite.set_instance_shader_parameter("amplitude", 5.0)
		_sprite.set_instance_shader_parameter("squash_amount", 0.15)
	)
