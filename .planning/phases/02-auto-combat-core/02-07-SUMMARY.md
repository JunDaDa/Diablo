---
phase: 02-auto-combat-core
plan: "07"
subsystem: combat
tags: [gdscript, player, skills, autocast, cooldown, melee-weapon, gut, tdd, godot]

requires:
  - phase: 02-auto-combat-core
    provides: "Player.gd with auto-movement and CharacterClass loading (02-04)"
  - phase: 02-auto-combat-core
    provides: "MeleeWeapon.tscn and Hitbox/Hurtbox system (02-05)"
  - phase: 02-auto-combat-core
    provides: "SkillData resource and warrior.tres with 2 skills (02-01, 02-03)"

provides:
  - "Player._process_skills(delta) auto-casts skills when cooldown reaches 0"
  - "Player._cast_skill() with DAMAGE_AOE and SELF_BUFF effect dispatch"
  - "Player skill cooldowns initialize at full value (no first-frame cast)"
  - "MeleeWeapon instantiated as Player child in _ready() with _owner_entity = self"
  - "4 passing skill autocast GUT tests covering fire/reset/guard/init scenarios"

affects:
  - 02-08
  - 02-09
  - phase-03-ai-pathfinding

tech-stack:
  added: []
  patterns:
    - "Skills initialize cooldowns to full value in _ready() to prevent first-frame cast"
    - "Player owns weapon lifecycle — preload + instantiate in _ready(), set _owner_entity = self"
    - "Skill logic tests are pure state/logic tests (no scene instantiation) for GUT headless compatibility"
    - "_apply_self_buff uses create_timer(duration, false) so buff pauses during freeze frames"

key-files:
  created: []
  modified:
    - diablo-client/scenes/entities/player/Player.gd
    - diablo-client/tests/unit/test_skill_autocast.gd

key-decisions:
  - "MeleeWeapon wired via Player._ready() (not World.tscn) — player owns its weapon, cleaner encapsulation"
  - "Skill cooldowns initialize to full cooldown value — prevents burst of skill casts on game start"
  - "SELF_BUFF restore timer uses process_always=false — buff duration is gameplay time, not real time"

patterns-established:
  - "Player owns weapon lifecycle: preload const, instantiate in _ready, set _owner_entity immediately"
  - "Skill cooldown loop: decrement → check <= 0 → cast → reset to full cooldown in same frame"

requirements-completed: [CMBT-01, CMBT-04, PROG-04]

duration: 3min
completed: 2026-03-16
---

# Phase 2 Plan 07: Skill Auto-Cast System Summary

**Player skill auto-cast loop with DAMAGE_AOE/SELF_BUFF dispatch, cooldown management, and MeleeWeapon child instantiation completing the full auto-combat loop**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-16T07:09:06Z
- **Completed:** 2026-03-16T07:12:06Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Extended Player.gd with full skill auto-cast system: `skills`, `_skill_cooldowns`, `_damage_multiplier`, `_process_skills()`, `_cast_skill()`, `_apply_aoe_damage()`, `_apply_self_buff()`
- Skills initialize at full cooldown value in `_ready()` — no burst casting on game start
- MeleeWeapon instantiated as Player child in `_ready()` with `_owner_entity = self` — player owns weapon lifecycle
- 4 real GUT tests replacing pending stubs: all pass (38/41 total suite, 3 pre-existing pending)

## Task Commits

Each task was committed atomically:

1. **Task 1: Add skill system to Player.gd** - `f632f18` (feat)
2. **Task 2: Wire MeleeWeapon + fill skill tests** - `3f20de8` (test)

**Plan metadata:** _(docs commit to follow)_

## Files Created/Modified
- `diablo-client/scenes/entities/player/Player.gd` - Added skills array, cooldowns, _process_skills(), _cast_skill(), _apply_aoe_damage(), _apply_self_buff(), MeleeWeapon instantiation
- `diablo-client/tests/unit/test_skill_autocast.gd` - Replaced 4 pending stubs with real passing logic/state tests

## Decisions Made
- **MeleeWeapon wired via Player._ready()** (not World.tscn): Player owns its weapon — cleaner than scene-editor wiring since `_owner_entity` is a live Node2D reference that must be set at runtime.
- **Skill cooldowns initialize to full value**: Prevents the "first-frame cast" pitfall where all skills fire immediately at game start.
- **SELF_BUFF restore timer uses `process_always=false`**: Buff duration is gameplay time. Timer pauses during freeze frames, matching player intent.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
- `godot` not in PATH on this machine — used `/f/Godot/Godot_v4.6.1-stable_win64_console.exe` directly (consistent with prior plans).

## Next Phase Readiness
- Full auto-combat loop is now complete: move → target → weapon attack + skill cast
- Player.gd exports `skills: Array[SkillData]` and `_damage_multiplier` for UI/HUD display in future phases
- MeleeWeapon auto-attacks independently via its own `_physics_process`
- Ready for 02-08 (enemy AI/death/loot) and 02-09 (game loop integration)

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*
