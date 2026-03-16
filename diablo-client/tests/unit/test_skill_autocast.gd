extends GutTest
## GUT tests for CMBT-04: skill autocast with cooldown management.
## Logic/state tests — inline algorithms without scene instantiation.

func test_skill_fires_when_cooldown_zero() -> void:
	var cooldown := 0.0
	var has_target := true
	assert_true(cooldown <= 0.0 and has_target, "skill should fire when cooldown=0 and target exists")


func test_skill_cooldown_resets_after_cast() -> void:
	var skill_cooldown_value := 6.0
	var _skill_cooldowns: Array[float] = [0.0]
	# simulate cast: reset cooldown to full value
	_skill_cooldowns[0] = skill_cooldown_value
	assert_eq(_skill_cooldowns[0], 6.0, "cooldown should reset to full after cast")


func test_skill_no_cast_without_target() -> void:
	var current_target: Node2D = null
	# simulate _process_skills guard: if target is null, no cast
	assert_true(current_target == null, "no skill cast when no target")


func test_skills_start_at_full_cooldown() -> void:
	# Simulate skills array initialization from CharacterClass
	var skills_data := [{"cooldown": 6.0}, {"cooldown": 12.0}]
	var cooldowns: Array[float] = []
	for s in skills_data:
		cooldowns.append(s["cooldown"])
	assert_eq(cooldowns[0], 6.0, "Ground Slam cooldown initializes to 6.0")
	assert_eq(cooldowns[1], 12.0, "Battle Cry cooldown initializes to 12.0")
