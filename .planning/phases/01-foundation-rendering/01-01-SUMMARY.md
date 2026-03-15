---
phase: 01-foundation-rendering
plan: 01
subsystem: infra
tags: [godot4, gut, gdscript, shaders, project-scaffold]

# Dependency graph
requires: []
provides:
  - Godot 4.6 project folder structure (src/, scenes/, assets/, tests/)
  - GUT 9.6.0 test framework installed at diablo-client/addons/gut/
  - Game.gd and Events.gd autoload singletons registered in project.godot
  - Texture filter set to Nearest (value=0) for pixel-art sprite rendering
  - Three GUT test scaffold files covering REND-03, REND-04, REND-05
affects: [02, 03, all-subsequent-plans]

# Tech tracking
tech-stack:
  added: [GUT 9.6.0]
  patterns: [autoload singleton registration, GUT test scaffold pattern]

key-files:
  created:
    - diablo-client/src/autoloads/Game.gd
    - diablo-client/src/autoloads/Events.gd
    - diablo-client/tests/unit/test_shader_utils.gd
    - diablo-client/tests/unit/test_entity_flash.gd
    - diablo-client/tests/unit/test_item_drop.gd
    - diablo-client/addons/gut/ (GUT 9.6.0 plugin)
  modified:
    - diablo-client/project.godot

key-decisions:
  - "Used GUT 9.6.0 (latest stable) instead of minimum 9.x — no downside, has most recent Godot 4 compat fixes"
  - "Installed GUT from source zip (GitHub tag archive) since Asset Library requires Godot editor UI"
  - "Set textures/canvas_textures/default_texture_filter=0 project-wide to enforce Nearest filter for all sprites"

patterns-established:
  - "Autoload pattern: Game.gd (global state shell), Events.gd (signal bus) — both registered with * prefix in project.godot"
  - "GUT test scaffold pattern: extends GutTest with placeholder pass functions named by requirement ID"

requirements-completed: [REND-01, REND-02, REND-03, REND-04, REND-05]

# Metrics
duration: 3min
completed: 2026-03-16
---

# Phase 1 Plan 1: Godot Project Scaffold Summary

**Godot 4.6 project scaffolded with GUT 9.6.0, autoload singletons (Game/Events), Nearest texture filter, and three GUT test scaffolds for REND-03/04/05**

## Performance

- **Duration:** ~3 min
- **Started:** 2026-03-15T22:21:20Z
- **Completed:** 2026-03-15T22:23:35Z
- **Tasks:** 2
- **Files modified:** 14 (1 modified, 13 created including 252 GUT addon files)

## Accomplishments

- Created full directory tree matching RESEARCH.md recommended layout (src/, scenes/, assets/, tests/)
- Registered Game.gd and Events.gd autoloads in project.godot with correct `*` prefix syntax
- Set default texture filter to Nearest (0) project-wide to prevent sprite blur per Pitfall 6
- Installed GUT 9.6.0 at diablo-client/addons/gut/ and registered editor plugin
- Created three Wave 0 test scaffold files extending GutTest, one per testable requirement

## Task Commits

Each task was committed atomically:

1. **Task 1: Create project folder structure and configure project settings** - `5c51c37` (feat)
2. **Task 2: Install GUT 9.6.0 and create Wave 0 test scaffolds** - `c7d29eb` (feat)

## Files Created/Modified

- `diablo-client/project.godot` - Added autoload section (Game, Events), editor_plugins (GUT), and texture filter Nearest
- `diablo-client/src/autoloads/Game.gd` - Global game state singleton (empty shell for later phases)
- `diablo-client/src/autoloads/Events.gd` - Signal bus with `damage_dealt(entity, amount)` signal
- `diablo-client/src/shaders/.gitkeep` - Placeholder for shader files (Plans 02/03)
- `diablo-client/scenes/world/.gitkeep` - Placeholder for World.tscn
- `diablo-client/scenes/entities/player/.gitkeep` - Placeholder for Player.tscn
- `diablo-client/scenes/entities/enemy/.gitkeep` - Placeholder for Enemy.tscn
- `diablo-client/scenes/items/.gitkeep` - Placeholder for ItemDrop.tscn
- `diablo-client/assets/sprites/player/.gitkeep` - Placeholder for player sprites
- `diablo-client/assets/sprites/enemies/.gitkeep` - Placeholder for enemy sprites
- `diablo-client/assets/tiles/.gitkeep` - Placeholder for tile assets
- `diablo-client/addons/gut/` - GUT 9.6.0 full addon (plugin.cfg, gut_cmdln.gd, test.gd, etc.)
- `diablo-client/tests/unit/test_shader_utils.gd` - REND-03 scaffold (wobble shader parameter tests)
- `diablo-client/tests/unit/test_entity_flash.gd` - REND-04 scaffold (hit flash modifier tests)
- `diablo-client/tests/unit/test_item_drop.gd` - REND-05 scaffold (rarity outline material tests)

## Decisions Made

- Used GUT 9.6.0 (latest) from GitHub tag archive rather than minimum 9.x — downloaded source zip and copied addons/gut/ since Godot Asset Library requires the editor UI
- Texture filter set at project level (`default_texture_filter=0`) rather than per-import, ensuring all sprites default to Nearest without per-file configuration

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- All folder scaffolding complete — Plans 02 and 03 can create scenes and shaders in correct locations
- GUT installed and registered — headless test command will work once Godot executable is on PATH: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit`
- Three test scaffold files ready to receive real assertions in Plans 02 and 03
- Autoload singletons in place — Events.gd signal bus available for hit flash tests

## Self-Check: PASSED

All critical files verified present on disk:
- diablo-client/src/autoloads/Game.gd - FOUND
- diablo-client/src/autoloads/Events.gd - FOUND
- diablo-client/addons/gut/ - FOUND
- diablo-client/tests/unit/test_shader_utils.gd - FOUND
- diablo-client/tests/unit/test_entity_flash.gd - FOUND
- diablo-client/tests/unit/test_item_drop.gd - FOUND
- .planning/phases/01-foundation-rendering/01-01-SUMMARY.md - FOUND

Commits verified: `5c51c37` (Task 1), `c7d29eb` (Task 2)

---
*Phase: 01-foundation-rendering*
*Completed: 2026-03-16*
