extends GutTest
## GUT tests for PROG-04: CharacterClass resource and warrior class data validation.
## Tests load actual .tres resource files — integration tests on the data layer.
## Preload all three resource scripts so Godot resolves typed exports in CharacterClass.

const _WeaponData = preload("res://src/resources/WeaponData.gd")
const _SkillData = preload("res://src/resources/SkillData.gd")
const _CharacterClass = preload("res://src/resources/CharacterClass.gd")

func test_character_class_resource_loads() -> void:
	var cls = _CharacterClass.new()
	assert_not_null(cls)
	assert_true(cls is Resource)

func test_character_class_warrior_stats() -> void:
	var warrior = load("res://assets/classes/warrior.tres")
	assert_not_null(warrior)
	assert_eq(warrior.class_name_display, "Warrior")
	assert_eq(warrior.base_health, 100)
	assert_eq(warrior.base_speed, 200.0)

func test_warrior_skills_array_populated() -> void:
	var warrior = load("res://assets/classes/warrior.tres")
	assert_eq(warrior.skills.size(), 2)
	assert_eq(warrior.skills[0].skill_name, "Ground Slam")
	assert_eq(warrior.skills[1].skill_name, "Battle Cry")

func test_skills_have_nonzero_cooldowns() -> void:
	var warrior = load("res://assets/classes/warrior.tres")
	for skill in warrior.skills:
		assert_gt(skill.cooldown, 0.0, "skill cooldown must be > 0 to prevent first-frame cast")

func test_warrior_has_starting_weapon() -> void:
	var warrior = load("res://assets/classes/warrior.tres")
	assert_not_null(warrior.starting_weapon)
	assert_eq(warrior.starting_weapon.weapon_type, _WeaponData.WeaponType.MELEE)
