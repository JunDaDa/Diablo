---
phase: 02-auto-combat-core
plan: 04
subsystem: combat
tags: [gdscript, gut, player, auto-movement, targeting, character-class, hurtbox, tdd]

# Dependency graph
requires:
  - phase: 02-auto-combat-core
    plan: 02
    provides: Enemy.gd with is_dead flag and take_damage(amount, source=null) contract
  - phase: 02-auto-combat-core
    plan: 03
    provides: warrior.tres CharacterClass resource with base_health/base_speed/skills
  - phase: 02-auto-combat-core
    plan: 01
    provides: Hurtbox.gd Area2D script, Events.gd damage_dealt signal
  - phase: 01-foundation-rendering
    provides: Player CharacterBody2D base, wobble/flash shaders, Events autoload

provides:
  - Player.gd rewritten for auto-combat — no Input, uses _update_target() + auto-movement
  - Player.current_target: Node2D cached nearest valid enemy using distance_squared_to
  - Player._update_target(): cache-pattern targeting (only re-scans when target invalid/dead)
  - Player.take_damage(amount, source=null) with health tracking and _flash_hit fix
  - Player.character_class: CharacterClass @export wired to warrior.tres at startup
  - Player.tscn with Hurtbox Area2D child (collision_layer=2, mask=0, radius=20)
  - World.tscn Player node wired to warrior.tres via character_class property
  - test_auto_movement.gd: 4 passing tests validating targeting algorithm inline

affects:
  - 02-05 (weapons/projectiles need current_target from Player for attack direction)
  - 02-06 (melee system needs ATTACK_RANGE=80 boundary from Player)
  - 03-enemy-ai (Player.tscn Hurtbox is in scene, ready for AI damage reception)
  - 04-itemization (character_class @export is the hook for class-specific stat scaling)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Cache-pattern targeting: _update_target() only re-scans group when current_target is null/dead — avoids O(n) search every frame"
    - "distance_squared_to for nearest-enemy search — avoids sqrt in tight physics loop"
    - "Inline algorithm tests: test_auto_movement.gd tests pure logic via helper function without instantiating Player scene"
    - "GDScript type annotation required: var direction: Vector2 = ... needed when type cannot be inferred from Dictionary value"

key-files:
  created:
    - diablo-client/tests/unit/test_auto_movement.gd
  modified:
    - diablo-client/scenes/entities/player/Player.gd
    - diablo-client/scenes/entities/player/Player.tscn
    - diablo-client/scenes/world/World.tscn

key-decisions:
  - "Player rewrite uses cache-pattern targeting: _update_target() skips group scan if current_target valid — prevents per-frame O(n) group lookup"
  - "take_damage signature updated to (amount: int, source: Node2D = null) for Hitbox.gd compatibility"
  - "test_auto_movement.gd uses Dictionary-based mock candidates (not Node2D) — lighter than test_targeting.gd pattern, sufficient for algorithm validation"
  - "GDScript inference limitation: var direction := on a Vector2 value from Dictionary['key'] fails; explicit : Vector2 annotation required"

patterns-established:
  - "Auto-movement pattern: _update_target() cache + velocity toward target if dist > ATTACK_RANGE else Vector2.ZERO"
  - "Phase 2 player is immortal: take_damage clamps to 0 but no death/queue_free — infinite health for testing"

requirements-completed: [CMBT-01, CMBT-02, PROG-04]

# Metrics
duration: 8min
completed: 2026-03-16
---

# Phase 2 Plan 4: Player Auto-Movement and Class Integration Summary

**Player.gd fully rewritten for auto-battle: removes all Input code, adds cache-pattern enemy targeting with distance_squared_to, wires CharacterClass resource from warrior.tres, adds Hurtbox to Player.tscn, and validates the targeting algorithm with 4 passing GUT tests**

## Performance

- **Duration:** 8 min
- **Started:** 2026-03-16T00:33:42Z
- **Completed:** 2026-03-16T00:41:42Z
- **Tasks:** 2 (TDD: RED + GREEN for each)
- **Files modified:** 4

## Accomplishments
- Player.gd fully rewritten — no Input references, pure auto-combat behavior
- _update_target() uses cache pattern (only re-scans when target is null/dead) with distance_squared_to for perf
- character_class @export wired to warrior.tres in World.tscn — stats load at _ready()
- Player.tscn Hurtbox added (same pattern as Enemy.tscn — Area2D, collision_layer=2, radius=20)
- 4 real passing tests in test_auto_movement.gd — algorithm validated without scene instantiation

## Task Commits

Each task was committed atomically:

1. **TDD RED: add failing auto-movement tests** - `363e432` (test)
2. **Task 1: Rewrite Player.gd for auto-movement and class integration** - `4b2e51d` (feat)
3. **Task 2: Add Hurtbox to Player.tscn, wire class in World** - `0a1bd7f` (feat)

_Note: TDD tasks have multiple commits (test RED → feat GREEN)_

## Files Created/Modified
- `diablo-client/scenes/entities/player/Player.gd` - Full rewrite: auto-movement, targeting, class loading, take_damage fix
- `diablo-client/scenes/entities/player/Player.tscn` - Added Hurtbox Area2D subtree (load_steps 4->6)
- `diablo-client/scenes/world/World.tscn` - Added warrior.tres ext_resource, set character_class on Player node
- `diablo-client/tests/unit/test_auto_movement.gd` - 4 real passing tests (was 3 pending stubs)

## Decisions Made
- Cache-pattern targeting: _update_target() only re-scans the "enemies" group when current_target is null or dead. Avoids O(n) group lookup every physics frame — same pattern referenced in STATE.md decisions.
- GDScript type annotation: `var direction := (pos - pos).normalized()` fails when the base value is a `Variant` from a Dictionary. Fixed with explicit `var direction: Vector2 = ...`. This is a GDScript inference limitation specific to untyped Dictionary values.
- Test approach: used Dictionary mocks `{pos: Vector2, is_dead: bool}` instead of full Node2D instances. This is lighter than test_targeting.gd's Node2D pattern and sufficient since we're testing the algorithm, not node lifecycle.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed GDScript type inference on Dictionary value**
- **Found during:** Task 1 RED phase (test file parse error)
- **Issue:** `var direction := (target["pos"] - player_pos).normalized()` caused parse error: "Cannot infer the type of 'direction' variable because the value doesn't have a set type." — Dictionary `[]` accessor returns Variant, so GDScript cannot infer Vector2.
- **Fix:** Changed to `var target_pos: Vector2 = target["pos"]` then `var direction: Vector2 = (target_pos - player_pos).normalized()`
- **Files modified:** diablo-client/tests/unit/test_auto_movement.gd
- **Verification:** GUT ran 4/4 tests passing after fix
- **Committed in:** `4b2e51d` (Task 1 feat commit)

---

**Total deviations:** 1 auto-fixed (Rule 1 - type inference bug in test file)
**Impact on plan:** Minimal — one-line type annotation fix. No scope change.

## Issues Encountered
- GUT reported "Ignoring script because it does not extend GutTest" on first run due to the parse error masking the class detection. The real error was the type inference failure on line 38, not a missing extends.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Player.gd exports current_target: Node2D — available for weapon targeting in plan 02-05/02-06
- ATTACK_RANGE=80 established as the player melee boundary
- Hurtbox is in Player.tscn — ready for Hitbox collision in weapon plans
- warrior.tres wired via character_class — stat scaling infrastructure in place for plan 04-itemization

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*
