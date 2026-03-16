extends GutTest
## Tests for Enemy health, damage reception, and death (CMBT-02).

var _enemy: Enemy = null

func before_each() -> void:
	_enemy = preload("res://scenes/entities/enemy/Enemy.tscn").instantiate()
	add_child(_enemy)

func after_each() -> void:
	if is_instance_valid(_enemy):
		_enemy.queue_free()
	_enemy = null

func test_enemy_has_default_health() -> void:
	assert_eq(_enemy.max_health, 50)
	assert_eq(_enemy.current_health, 50)
	assert_false(_enemy.is_dead)

func test_take_damage_reduces_health() -> void:
	_enemy.take_damage(20)
	assert_eq(_enemy.current_health, 30)

func test_take_damage_emits_damage_dealt_signal() -> void:
	watch_signals(Events)
	_enemy.take_damage(15)
	assert_signal_emitted_with_parameters(Events, "damage_dealt", [_enemy, 15])

func test_take_damage_kills_when_health_reaches_zero() -> void:
	_enemy.take_damage(50)
	assert_true(_enemy.is_dead)

func test_take_damage_ignored_when_dead() -> void:
	_enemy.is_dead = true
	_enemy.current_health = 50
	_enemy.take_damage(10)
	assert_eq(_enemy.current_health, 50, "Dead enemy should not take damage")

func test_die_emits_enemy_died_signal() -> void:
	watch_signals(Events)
	_enemy.take_damage(100)
	assert_signal_emitted_with_parameters(Events, "enemy_died", [_enemy])
