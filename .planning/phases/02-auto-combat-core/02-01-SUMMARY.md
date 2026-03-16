---
phase: 02-auto-combat-core
plan: 01
subsystem: combat
tags: [gdscript, gut, resources, hitbox, hurtbox, tdd]

# Dependency graph
requires:
  - phase: 01-foundation-rendering
    provides: GUT 9.6.0 test infrastructure, Player/Enemy class_name contracts, Events autoload with damage_dealt signal

provides:
  - CharacterClass Resource with base stats and skills array
  - WeaponData Resource with damage, cooldown, range, weapon type enum
  - SkillData Resource with cooldown, effect type enum, radius
  - Hitbox Area2D with set_deferred enable/disable and area_entered guard
  - Hurtbox Area2D with set_deferred enable/disable
  - GUT test stubs for all Phase 2 requirements (CMBT-01 through CMBT-05, PROG-04)

affects:
  - 02-auto-combat-core (all subsequent plans reference these class_names)
  - 03-enemy-ai (Enemy will get Hurtbox child node)
  - 04-itemization (WeaponData is the weapon stat carrier)
  - 06-progression (CharacterClass links to SkillData arrays)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Resource subclasses for data-only types (no Node overhead)"
    - "set_deferred for all physics-touching property changes in enable/disable methods"
    - "area is ClassName guard before Hitbox damage dispatch"
    - "pending() stubs in GUT for Nyquist compliance without premature assertions"

key-files:
  created:
    - diablo-client/src/resources/CharacterClass.gd
    - diablo-client/src/resources/WeaponData.gd
    - diablo-client/src/resources/SkillData.gd
    - diablo-client/src/combat/Hitbox.gd
    - diablo-client/src/combat/Hurtbox.gd
    - diablo-client/tests/unit/test_auto_movement.gd
    - diablo-client/tests/unit/test_targeting.gd
    - diablo-client/tests/unit/test_weapon_hitbox.gd
    - diablo-client/tests/unit/test_skill_autocast.gd
    - diablo-client/tests/unit/test_hit_juice.gd
    - diablo-client/tests/unit/test_character_class.gd
  modified: []

key-decisions:
  - "Hitbox._on_area_entered uses is_instance_valid + area is Hurtbox guard before any damage dispatch — prevents deferred-deletion crashes"
  - "enable/disable on both Hitbox and Hurtbox use set_deferred for all CollisionShape2D.disabled, monitoring, monitorable — required for calls from _physics_process"
  - "WeaponData uses enum WeaponType { MELEE, RANGED } inside the class — avoids global namespace collision"
  - "Hitbox calls take_damage(damage, source) with source parameter — allows future damage attribution without interface breakage"

patterns-established:
  - "Combat collision classes: Hitbox (attacker side, mask=layer2) / Hurtbox (defender side, layer=layer2) — layers set in scene editor only"
  - "Resource subclass pattern: class_name X extends Resource with @export fields and sensible defaults"
  - "GUT stub pattern: pending('REQ-ID') with requirement ID comment in file header"

requirements-completed:
  - CMBT-01
  - CMBT-02
  - CMBT-03
  - CMBT-04
  - CMBT-05
  - PROG-04

# Metrics
duration: 3min
completed: 2026-03-16
---

# Phase 02 Plan 01: Type Contracts and Test Scaffolding Summary

**5 GDScript Resource/Area2D type contracts (CharacterClass, WeaponData, SkillData, Hitbox, Hurtbox) plus 6 GUT pending-test stubs covering all Phase 2 requirements**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-16T00:13:17Z
- **Completed:** 2026-03-16T00:16:16Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Created CharacterClass, WeaponData, SkillData as Resource subclasses with typed @export fields and enums — downstream plans can now reference these class_names without parse errors
- Created Hitbox and Hurtbox Area2D classes using set_deferred for all physics property changes; Hitbox._on_area_entered guards against invalid instances and wrong types before dispatching damage
- Created 6 GUT stub files (19 pending tests total) covering CMBT-01 through CMBT-05 and PROG-04; GUT reports 10 passing (Phase 1) + 19 pending, 0 failures

## Task Commits

Each task was committed atomically:

1. **Task 1: Resource type scripts and Hitbox/Hurtbox combat classes** - `a1a078a` (feat)
2. **Task 2: GUT test stubs for all Phase 2 requirements** - `a32ecc9` (test)

**Plan metadata:** (docs commit follows)

## Files Created/Modified

- `diablo-client/src/resources/CharacterClass.gd` - CharacterClass Resource with base_health, base_speed, base_damage_multiplier, starting_weapon, skills array
- `diablo-client/src/resources/WeaponData.gd` - WeaponData Resource with damage, attack_cooldown, attack_duration, attack_range, WeaponType enum
- `diablo-client/src/resources/SkillData.gd` - SkillData Resource with cooldown, damage, EffectType enum, radius, duration, icon
- `diablo-client/src/combat/Hitbox.gd` - Hitbox Area2D with enable/disable (set_deferred), area_entered signal handler with Hurtbox guard
- `diablo-client/src/combat/Hurtbox.gd` - Hurtbox Area2D with enable/disable (set_deferred)
- `diablo-client/tests/unit/test_auto_movement.gd` - 3 pending stubs for CMBT-01
- `diablo-client/tests/unit/test_targeting.gd` - 3 pending stubs for CMBT-02
- `diablo-client/tests/unit/test_weapon_hitbox.gd` - 3 pending stubs for CMBT-03
- `diablo-client/tests/unit/test_skill_autocast.gd` - 4 pending stubs for CMBT-04
- `diablo-client/tests/unit/test_hit_juice.gd` - 3 pending stubs for CMBT-05
- `diablo-client/tests/unit/test_character_class.gd` - 3 pending stubs for PROG-04

## Decisions Made

- Hitbox uses `is_instance_valid(area)` guard before `area is Hurtbox` check to handle Godot's deferred deletion safely
- `enable()`/`disable()` on both classes use `set_deferred` for all three properties (CollisionShape2D.disabled, monitoring, monitorable) — this is required when these methods are called from `_physics_process` callbacks
- `take_damage(damage, source)` signature includes `source` parameter for future damage attribution (crits, lifesteal, kill credit) without requiring a later interface break
- CollisionLayer/Mask values are left to the scene editor — scripts only document the intent in comments

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- Godot executable not on PATH — found at `F:/GoDot/Godot_v4.6.1-stable_win64.exe`. GUT `--path` flag required instead of `cd` approach from plan's verify commands. No functional impact.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- All Phase 2 class_names are now resolvable: CharacterClass, WeaponData, SkillData, Hitbox, Hurtbox
- All Phase 2 test files exist; downstream plans can replace `pending()` with real assertions
- GUT suite exits clean — CI baseline established for Phase 2
- Plan 02-02 (auto-movement + targeting) can proceed immediately

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*

## Self-Check: PASSED

All 11 created files exist on disk. Both task commits (a1a078a, a32ecc9) confirmed in git log.
