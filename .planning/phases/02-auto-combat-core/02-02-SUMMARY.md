---
phase: 02-auto-combat-core
plan: 02
subsystem: combat
tags: [gdscript, gut, enemy, hurtbox, health, tdd, events]

# Dependency graph
requires:
  - phase: 02-auto-combat-core
    plan: 01
    provides: Hurtbox.gd Area2D contract, Events.gd damage_dealt signal, GUT test stubs for targeting
  - phase: 01-foundation-rendering
    provides: Enemy CharacterBody2D base, wobble/flash shaders, Events autoload

provides:
  - Enemy with max_health/current_health/is_dead and take_damage(amount, source=null)
  - Enemy._die() emitting Events.enemy_died before queue_free()
  - Enemy.tscn with Hurtbox Area2D child (collision_layer=2, mask=0, radius=20)
  - Events.gd enemy_died and skill_cast signals
  - test_enemy_health.gd (6 passing tests for damage/death contract)
  - test_targeting.gd 3 real passing tests (nearest-distance, dead exclusion, freed/null safety)

affects:
  - 02-04 (player targeting needs is_dead flag — now available)
  - 02-05, 02-06 (weapons and projectiles need take_damage() — contract now established)
  - 03-enemy-ai (Hurtbox is in scene, ready for AI plan)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Flash tween tracking: kill() previous _flash_tween before reassign to prevent callback pile-up under rapid hits"
    - "Store randomized _wobble_speed as class var so flash-restore callback restores correct per-instance speed"
    - "TDD pure-algorithm test: targeting logic implemented inline in test class, no scene instantiation required"
    - "Inner class _DeadEnemy extends Node2D inside test for controlled is_dead property"

key-files:
  created:
    - diablo-client/tests/unit/test_enemy_health.gd
  modified:
    - diablo-client/scenes/entities/enemy/Enemy.gd
    - diablo-client/scenes/entities/enemy/Enemy.tscn
    - diablo-client/src/autoloads/Events.gd
    - diablo-client/tests/unit/test_targeting.gd

key-decisions:
  - "Targeting algorithm tests are pure inline logic (no Player scene instantiation) — tests the algorithm contract, not integration"
  - "_flash_tween tracked as class var and kill()ed before reassign — prevents stacked tween callbacks under rapid damage"
  - "_wobble_speed stored as class var so flash-restore callback reuses same randomized speed (no re-randomize)"
  - "enemy_died and skill_cast signals added to Events.gd in this plan (owned file, no conflict with 02-03)"

patterns-established:
  - "Dead-guard pattern: if is_dead: return at top of take_damage() and _die()"
  - "Double-call guard on _die(): if is_dead: return; is_dead = true ensures idempotent death"

requirements-completed: [CMBT-02]

# Metrics
duration: 5min
completed: 2026-03-16
---

# Phase 2 Plan 02: Enemy Health and Hurtbox Summary

**Enemy gets health/death contract (take_damage, is_dead, _die, enemy_died signal) and Hurtbox Area2D in scene; targeting algorithm tests pass with real asserts**

## Performance

- **Duration:** 5 min
- **Started:** 2026-03-16T00:18:37Z
- **Completed:** 2026-03-16T00:23:22Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Rewrote Enemy.gd with max_health/current_health/is_dead and full take_damage/die/flash pipeline
- Fixed flash tween stacking bug by tracking _flash_tween and kill()ing before reassign
- Added Hurtbox Area2D child to Enemy.tscn (collision_layer=2, radius=20) wired to Hurtbox.gd
- Added enemy_died and skill_cast to Events.gd global signal bus
- Replaced all 3 pending stubs in test_targeting.gd with real passing asserts

## Task Commits

Each task was committed atomically:

1. **Task 1: Rewrite Enemy.gd with health, is_dead, and death signal** - `2923ba0` (feat)
2. **Task 2: Add Hurtbox to Enemy.tscn + fill targeting tests** - `74e03e6` (feat)

**Plan metadata:** `97f20c3` (docs: complete plan summary)

_Note: TDD tasks — tests written first (RED confirmed), then implementation (GREEN), no refactor needed._

## Files Created/Modified

- `diablo-client/scenes/entities/enemy/Enemy.gd` - Full rewrite: health vars, take_damage(amount, source=null), _die(), _flash_tween bug fix, _wobble_speed class var
- `diablo-client/scenes/entities/enemy/Enemy.tscn` - Added Hurtbox Area2D + CircleShape2D subtree
- `diablo-client/src/autoloads/Events.gd` - Added enemy_died(enemy) and skill_cast(caster, skill) signals
- `diablo-client/tests/unit/test_enemy_health.gd` - New: 6 passing TDD tests for health/damage/death
- `diablo-client/tests/unit/test_targeting.gd` - Replaced 3 pending stubs with real passing algorithm tests

## Decisions Made

- Targeting tests use a `_find_nearest()` helper implemented inline in the test class — tests the algorithm contract (nearest-distance, dead exclusion, freed/null safety) without Player scene overhead.
- `_flash_tween` tracked as a class var and `kill()`ed before reassignment to prevent tween callback stacking under rapid damage.
- `_wobble_speed` stored as a class var so the flash-restore tween callback restores the original per-instance speed (not re-randomized).
- `enemy_died` and `skill_cast` signals added to Events.gd in this plan (it's the owned file; no conflict with plan 02-03).

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- Godot executable not on PATH — used `F:/GoDot/Godot_v4.6.1-stable_win64.exe --path` pattern (known from 02-01, no impact).

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Enemy damage reception contract fully established — plans 02-05 and 02-06 (weapons/projectiles) can call `take_damage()` directly.
- `is_dead` flag available — plan 02-04 (player targeting) can filter dead enemies from targeting candidates.
- Hurtbox is in Enemy.tscn — hitbox/hurtbox collision detection from plan 02-01 is now wired up end-to-end.
- 19/35 tests passing, 16 pending (expected stubs for CMBT-03, CMBT-04, CMBT-05, PROG-04).

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*
