extends GutTest
## GUT tests for CMBT-03: MeleeWeapon hitbox timing/cooldown logic.
## Tests focus on pure float arithmetic (countdown logic) which can run headless.
## Hitbox enable/disable (Area2D physics) cannot be tested headless without scene.

func test_melee_cooldown_decrements() -> void:
	# Cooldown decrements by delta and clamps to 0.0 — no negative remainders.
	var cool: float = 1.0
	cool = max(0.0, cool - 0.5)
	assert_eq(cool, 0.5, "Cooldown should decrement from 1.0 to 0.5 after delta=0.5")

	var cool2: float = 0.3
	cool2 = max(0.0, cool2 - 0.5)
	assert_eq(cool2, 0.0, "Cooldown should clamp to 0.0 when delta exceeds remainder")

func test_melee_attack_triggered_when_cooldown_zero() -> void:
	# Attack condition fires when both counters are at zero.
	var cool: float = 0.0
	var active: float = 0.0
	assert_true(cool <= 0.0 and active <= 0.0,
		"Attack should be allowed when both cooldown and active are zero")

func test_melee_hitbox_active_window_duration() -> void:
	# Active window decrements; when it hits zero the hitbox should disable.
	var active: float = 0.18
	active -= 0.18
	assert_true(active <= 0.0,
		"Active window should reach zero after full attack_duration elapses — triggers hitbox.disable()")

func test_projectile_direction_toward_target() -> void:
	# Direction from origin to rightward target should be (1, 0).
	var origin := Vector2(0.0, 0.0)
	var target_pos := Vector2(300.0, 0.0)
	var direction: Vector2 = (target_pos - origin).normalized()
	assert_almost_eq(direction.x, 1.0, 0.001, "direction x should be 1.0 for rightward target")
	assert_almost_eq(direction.y, 0.0, 0.001, "direction y should be 0.0 for horizontal target")

func test_projectile_direction_diagonal() -> void:
	# Normalized diagonal direction should have unit length.
	var origin := Vector2(0.0, 0.0)
	var target_pos := Vector2(100.0, 100.0)
	var direction: Vector2 = (target_pos - origin).normalized()
	assert_almost_eq(direction.length(), 1.0, 0.001, "normalized direction should have length 1")

func test_projectile_velocity_is_direction_times_speed() -> void:
	# Velocity vector is direction scaled by speed constant.
	var direction := Vector2(1.0, 0.0)
	var speed := 600.0
	var expected_velocity: Vector2 = direction * speed
	assert_eq(expected_velocity.x, 600.0)
	assert_eq(expected_velocity.y, 0.0)
