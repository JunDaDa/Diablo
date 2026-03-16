---
phase: 02-auto-combat-core
plan: "08"
subsystem: combat
tags: [gdscript, game-feel, screen-shake, freeze-frame, camera, juice, autoload, gut, tdd, godot]

requires:
  - phase: 02-auto-combat-core
    provides: "Events.gd damage_dealt signal (02-02)"
  - phase: 02-auto-combat-core
    provides: "Player.gd with take_damage() and Camera2D in Player.tscn (02-04)"

provides:
  - "Game.freeze_frame(duration) sets Engine.time_scale=0 then restores via create_timer(duration, true)"
  - "Game.screen_shake(camera, magnitude, duration) tweens Camera2D.offset 6 steps then back to zero"
  - "Game.register_camera() / get_camera() for camera reference management"
  - "World._on_damage_dealt connects Events.damage_dealt and triggers juice on every hit"
  - "Player._ready() registers Camera2D with Game autoload"
  - "3 passing GUT tests for hit juice components"

affects:
  - 02-09
  - phase-03-ai-pathfinding

tech-stack:
  added: []
  patterns:
    - "process_always=true on create_timer is mandatory for timers to fire when Engine.time_scale=0"
    - "freeze_frame() called fire-and-forget (no await at call site) — coroutine runs independently"
    - "Camera reference registered via autoload (Game.register_camera) — avoids path lookups from World"
    - "World.gd as juice coordinator — connects global signal, holds no local camera ref"

key-files:
  created: []
  modified:
    - diablo-client/src/autoloads/Game.gd
    - diablo-client/scenes/world/World.gd
    - diablo-client/scenes/entities/player/Player.gd
    - diablo-client/tests/unit/test_hit_juice.gd

key-decisions:
  - "create_timer(duration, true) — process_always=true flag is the single most critical correctness point: without it the game freeze becomes permanent because the timer never fires when time_scale=0"
  - "Camera registered in Game autoload via register_camera() — Player calls this in _ready(), World uses Game.get_camera() — avoids fragile path lookups"
  - "freeze_frame() called fire-and-forget from World._on_damage_dealt — no await at call site, coroutine restores time_scale independently"
  - "SELF_BUFF restore timer uses process_always=false (plan 02-07 decision) — buff duration is gameplay time, pauses during freeze frames; freeze_frame timer uses process_always=true — it needs real-time to unfreeze"

patterns-established:
  - "Async juice pattern: fire-and-forget freeze_frame() from signal handler, coroutine owns its own lifecycle"
  - "Camera registry via autoload: Player registers on _ready(), any system can get camera without scene tree traversal"

requirements-completed: [CMBT-05]

duration: 4min
completed: 2026-03-16
---

# Phase 2 Plan 8: Hit Juice (Freeze Frame + Screen Shake) Summary

**Freeze frame via Engine.time_scale=0 + create_timer(process_always=true) and Camera2D offset tween wired to every damage event through World._on_damage_dealt**

## Performance

- **Duration:** 4 min
- **Started:** 2026-03-16T00:57:19Z
- **Completed:** 2026-03-16T00:58:15Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments
- Game.gd implements freeze_frame() with mandatory process_always=true pattern and screen_shake() with 6-step Camera2D offset tween
- Game.gd provides camera registry (register_camera/get_camera) so World can trigger shake without scene path lookups
- World.gd connects Events.damage_dealt and triggers both freeze and shake fire-and-forget on every hit
- Player._ready() registers its Camera2D child with Game autoload
- test_hit_juice.gd: 3 real tests replacing pending stubs — Engine.time_scale settability, Camera2D.offset existence, duration constant sanity

## Task Commits

Each task was committed atomically:

1. **Task 1: Game.gd freeze_frame/screen_shake + Player camera registration** - `7d3e7fc` (feat)
2. **Task 2: World.gd damage_dealt wiring** - `ab3ed73` (feat)

## Files Created/Modified
- `diablo-client/src/autoloads/Game.gd` - freeze_frame(), screen_shake(), register_camera(), get_camera()
- `diablo-client/scenes/world/World.gd` - connects Events.damage_dealt, triggers juice on hit
- `diablo-client/scenes/entities/player/Player.gd` - calls Game.register_camera($Camera2D) in _ready()
- `diablo-client/tests/unit/test_hit_juice.gd` - 3 real tests replacing pending stubs

## Decisions Made
- create_timer(duration, true) is non-negotiable: process_always=true ensures the timer fires even with time_scale=0. This is the single most critical correctness requirement of this plan.
- Camera registered via Game autoload rather than get_tree().get_nodes_in_group() path lookups — avoids fragile runtime tree traversal and works correctly before World is in the scene.
- fire-and-forget call pattern for freeze_frame: World does not await it — the coroutine runs to completion independently and restores time_scale.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
- Godot binary was not on PATH; found at `F:\GoDot\Godot_v4.6.1-stable_win64_console.exe`.

## Next Phase Readiness
- Hit juice system is wired and functional: every damage event triggers freeze + shake
- Plan 02-09 (visual verification checkpoint) can now validate the juice feel in-game
- Camera2D is in Player.tscn with position_smoothing enabled, zoom=0.8

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*
