---
phase: 01-foundation-rendering
plan: 03
subsystem: rendering
tags: [godot4, shaders, glsl, canvas_item, instance_uniforms, y_sort, tdd, gut]

# Dependency graph
requires:
  - 01-01 (project scaffold, GUT, autoloads)
  - 01-02 (Player.tscn, Enemy.tscn, World.tscn, entity scripts with take_damage() stubs)
provides:
  - wobble.gdshader: vertex shader for idle bounce animation with per-instance randomized speed (REND-03)
  - hit_flash.gdshader: fragment shader for white flash on take_damage() (REND-04)
  - outline.gdshader: fragment shader for item rarity border (REND-05)
  - Player.gd: full shader wiring — wobble in _ready(), flash in take_damage(), wobble restored after flash tween
  - Enemy.gd: identical shader wiring as Player
  - ItemDrop.tscn + ItemDrop.gd: Area2D scene with apply_rarity_outline() method
  - 10 GUT unit tests green across 3 test files
affects: [02-combat, 04-itemization]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "canvas_item vertex shader using TIME + sin() for GPU-driven wobble bounce"
    - "instance uniform float wobble_speed — one ShaderMaterial shared per entity type, per-node speed via set_instance_shader_parameter()"
    - "Hit flash: separate ShaderMaterial swapped onto sprite during flash, wobble restored after tween via tween_callback()"
    - "Outline shader: if-else branching (no early return) required for GL Compatibility headless renderer"
    - "8-neighbor sampling via TEXTURE_PIXEL_SIZE for outline edge detection"
    - "Vertex expansion in outline shader: VERTEX += normalize(VERTEX) * outline_width to prevent clipping"
    - "Rarity->material map as const Dictionary: null values for normal/magic, config dict for rare/unique"

key-files:
  created:
    - diablo-client/src/shaders/wobble.gdshader
    - diablo-client/src/shaders/hit_flash.gdshader
    - diablo-client/src/shaders/outline.gdshader
    - diablo-client/scenes/items/ItemDrop.gd
    - diablo-client/scenes/items/ItemDrop.tscn
  modified:
    - diablo-client/scenes/entities/player/Player.gd
    - diablo-client/scenes/entities/enemy/Enemy.gd
    - diablo-client/tests/unit/test_shader_utils.gd
    - diablo-client/tests/unit/test_entity_flash.gd
    - diablo-client/tests/unit/test_item_drop.gd

key-decisions:
  - "Outline shader uses if-else branching instead of early return — GL Compatibility headless renderer rejects 'return' in fragment function"
  - "Flash implementation swaps full ShaderMaterial (not a uniform on wobble material) — keeps wobble and flash as independent concerns, flash restores wobble via tween callback"
  - "instance uniform approach for wobble_speed confirmed working: set_instance_shader_parameter on Sprite2D node, not on ShaderMaterial"
  - "Manually updated .godot/global_script_class_cache.cfg (gitignored) to register ItemDrop class for headless test run — editor will regenerate on next open"

patterns-established:
  - "Shader TDD pattern: write test using load() to reference shader, run headless to catch GLSL errors before visual test"
  - "Shader material swap pattern: create ShaderMaterial in _ready(), use set_instance_shader_parameter on the CanvasItem node"

requirements-completed: [REND-03, REND-04, REND-05]

# Metrics
duration: ~9 min
completed: 2026-03-16
---

# Phase 1 Plan 3: GPU Shaders (Wobble, Hit Flash, Outline) Summary

**Three canvas_item GPU shaders wired into entity scripts and ItemDrop: per-instance wobble bounce via instance uniforms, white hit flash with tween restore, and 8-neighbor outline for rare/unique item rarity**

## Performance

- **Duration:** ~9 min
- **Started:** 2026-03-15T22:29:28Z
- **Completed:** 2026-03-16T22:38:00Z
- **Tasks:** 2 completed (Task 3 awaiting visual verification checkpoint)
- **Files modified:** 10 (5 created, 5 modified)

## Accomplishments

- Created wobble.gdshader with instance uniform wobble_speed, sine vertical bounce + UV squash/stretch (X +15%, Y -15% at peak)
- Created hit_flash.gdshader with flash_modifier uniform; Player.gd and Enemy.gd apply flash in take_damage(), restore wobble via tween callback after 0.12s
- Created outline.gdshader with 8-neighbor edge sampling and vertex expansion; ItemDrop.gd maps rarity to ShaderMaterial (rare=yellow 2px, unique=gold 3px, normal/magic=null)
- All 10 GUT unit tests pass headlessly across 3 test suites

## Task Commits

Each task was committed atomically:

1. **Task 1 RED: Failing tests for wobble/flash shaders** - `3546921` (test)
2. **Task 1 GREEN: wobble.gdshader, hit_flash.gdshader, Player.gd, Enemy.gd** - `fd32420` (feat)
3. **Task 2 RED: Failing tests for ItemDrop outline** - `9ab876e` (test)
4. **Task 2 GREEN: outline.gdshader, ItemDrop.gd, ItemDrop.tscn** - `ce6641a` (feat)

_Note: TDD tasks committed as RED then GREEN phases_

## Files Created/Modified

- `diablo-client/src/shaders/wobble.gdshader` - Vertex shader: sine bounce + UV squash/stretch, instance uniform wobble_speed
- `diablo-client/src/shaders/hit_flash.gdshader` - Fragment shader: mix texture toward white via flash_modifier, alpha-aware
- `diablo-client/src/shaders/outline.gdshader` - Fragment shader: 8-neighbor edge detection with if-else (no early return), vertex expansion
- `diablo-client/scenes/entities/player/Player.gd` - Full shader wiring: wobble in _ready(), flash tween in take_damage(), wobble restore callback
- `diablo-client/scenes/entities/enemy/Enemy.gd` - Identical shader wiring as Player
- `diablo-client/scenes/items/ItemDrop.gd` - apply_rarity_outline() method with RARITY_OUTLINE const dict
- `diablo-client/scenes/items/ItemDrop.tscn` - Area2D with Sprite2D and CollisionShape2D
- `diablo-client/tests/unit/test_shader_utils.gd` - 2 tests: wobble instance param set/get
- `diablo-client/tests/unit/test_entity_flash.gd` - 2 tests: flash_modifier param + damage signal
- `diablo-client/tests/unit/test_item_drop.gd` - 6 tests: rarity->material assignment, color values, width

## Decisions Made

- **Outline shader if-else branching:** The `return` statement in fragment functions is rejected by Godot's GL Compatibility headless (dummy) renderer. Rewrote using nested if-else. This doesn't affect runtime behavior in the actual GL Compatibility renderer but allows headless test validation.
- **Flash as material swap:** Instead of adding flash_modifier to the wobble shader, take_damage() replaces the sprite's material with a dedicated flash ShaderMaterial, then restores the wobble material via tween_callback. This keeps the two shaders independent and avoids needing to merge their uniforms.
- **Instance uniform confirmed:** set_instance_shader_parameter() is called on the Sprite2D CanvasItem node (not on the ShaderMaterial). Tests confirm the parameter persists per-node.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Outline shader early return rejected by GL Compatibility dummy renderer**
- **Found during:** Task 2 (outline shader tests)
- **Issue:** `return` statement in GLSL fragment function compiled fine in the real renderer but produced "Using 'return' in the 'fragment' processor function is incorrect" error in Godot headless/dummy renderer, causing 1/6 tests to fail
- **Fix:** Rewrote fragment function using if-else branching instead of early return. Functionally identical in the real renderer.
- **Files modified:** `diablo-client/src/shaders/outline.gdshader`
- **Verification:** All 6 test_item_drop.gd tests pass headlessly after fix
- **Committed in:** `ce6641a` (Task 2 GREEN commit)

---

**Total deviations:** 1 auto-fixed (Rule 1 - Bug)
**Impact on plan:** Required fix for headless test validation. No change to runtime visual behavior.

## Issues Encountered

- `--headless --import` crashes with signal 11 after successfully scanning class names (editor UI segfault in headless mode). Workaround: manually updated `.godot/global_script_class_cache.cfg` (gitignored) to register ItemDrop class for the test run. The Godot editor regenerates this file automatically when opened normally.
- `-gdir=res://tests/` GUT flag did not discover tests in headless mode after manual cache update. Tests run successfully with explicit `-gtest=file1,file2,file3` flag.

## User Setup Required

**Visual verification required (Task 3 checkpoint):** Open Godot editor at `F:\Diablo\diablo-client`, press F5, and verify:
- Sprites wobble continuously with visible vertical bounce (~5px) and squash/stretch
- Two sprites wobble at visibly different speeds (not in sync)
- take_damage() on player produces white flash that fades over ~0.12s, then wobble resumes
- ItemDrop with apply_rarity_outline("rare") shows yellow 2px outline
- ItemDrop with apply_rarity_outline("unique") shows gold 3px outline
- Normal/magic items show no outline

## Next Phase Readiness

- All 5 REND requirements implemented (REND-01, REND-02 from Plan 02; REND-03, REND-04, REND-05 from this plan)
- Full GUT suite: 10/10 tests passing headlessly
- Phase 1 complete pending human visual checkpoint approval
- Phase 2 (combat) can begin once visual checkpoint passes

## Self-Check: PASSED

All critical files verified present on disk:
- diablo-client/src/shaders/wobble.gdshader - FOUND
- diablo-client/src/shaders/hit_flash.gdshader - FOUND
- diablo-client/src/shaders/outline.gdshader - FOUND
- diablo-client/scenes/entities/player/Player.gd - FOUND
- diablo-client/scenes/entities/enemy/Enemy.gd - FOUND
- diablo-client/scenes/items/ItemDrop.tscn - FOUND
- diablo-client/scenes/items/ItemDrop.gd - FOUND
- .planning/phases/01-foundation-rendering/01-03-SUMMARY.md - FOUND

Commits verified: `3546921` (Task 1 RED), `fd32420` (Task 1 GREEN), `9ab876e` (Task 2 RED), `ce6641a` (Task 2 GREEN)

---
*Phase: 01-foundation-rendering*
*Completed: 2026-03-16*
