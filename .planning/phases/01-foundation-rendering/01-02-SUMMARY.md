---
phase: 01-foundation-rendering
plan: 02
subsystem: rendering
tags: [godot4, isometric, tilemapLayer, y-sort, sprites, scenes]

# Dependency graph
requires:
  - 01-01 (project scaffold, autoloads, GUT)
provides:
  - World.tscn with correct Y-sort hierarchy (GroundLayer OFF, SortableLayer ON)
  - Player.tscn with Camera2D physics-synced follow at zoom 2.0
  - Enemy.tscn with Sprite2D placeholder
  - tileset.tres with ISOMETRIC tile shape 128x64
  - Brotato placeholder sprites (potato.png, enemy_placeholder.png)
  - main_scene set to World.tscn so F5 launches the game
affects: [03]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "TileMapLayer Y-sort hierarchy: GroundLayer(OFF) > SortableLayer(ON) > WallLayer(ON) + Entities(ON)"
    - "CharacterBody2D entity pattern with take_damage() signal relay to Events bus"
    - "Camera2D as child of Player with process_callback=PHYSICS for physics-synced smooth follow"

key-files:
  created:
    - diablo-client/scenes/world/World.tscn
    - diablo-client/scenes/entities/player/Player.tscn
    - diablo-client/scenes/entities/player/Player.gd
    - diablo-client/scenes/entities/enemy/Enemy.tscn
    - diablo-client/scenes/entities/enemy/Enemy.gd
    - diablo-client/assets/tiles/tileset.tres
    - diablo-client/assets/sprites/player/potato.png
    - diablo-client/assets/sprites/enemies/enemy_placeholder.png
  modified:
    - diablo-client/project.godot

key-decisions:
  - "Used baby_alien.png from Brotato enemies as enemy placeholder — first alphabetically, recognizable character sprite"
  - "tileset.tres uses TileSetAtlasSource with null texture — sufficient for Y-sort shape/size params; tile visuals assigned in editor"
  - "Camera2D zoom=2.0 matches Brotato close-up perspective per CONTEXT.md"

# Metrics
duration: ~1 min
completed: 2026-03-16
---

# Phase 1 Plan 2: Isometric World Scene Summary

**Isometric TileMapLayer world with Y-sort hierarchy, Brotato placeholder sprites, Player/Enemy CharacterBody2D entities, and Camera2D physics-synced follow at zoom 2.0**

## Performance

- **Duration:** ~1 min
- **Started:** 2026-03-15T22:26:06Z
- **Completed:** 2026-03-15T22:27:20Z
- **Tasks:** 2
- **Files modified:** 9 (1 modified, 8 created)

## Accomplishments

- Copied potato.png from Brotato player sprites and baby_alien.png as enemy_placeholder.png
- Created tileset.tres with tile_shape=ISOMETRIC (1) and tile_size=(128,64) using TileSetAtlasSource
- Created World.tscn with correct Y-sort hierarchy: GroundLayer Y-sort OFF, SortableLayer/WallLayer/Entities Y-sort ON
- Created Player.tscn with Sprite2D (potato.png), Camera2D as child (zoom 2.0, CAMERA2D_PROCESS_PHYSICS)
- Created Enemy.tscn with Sprite2D (enemy_placeholder.png)
- Created Player.gd and Enemy.gd with take_damage() signal relay stubs (Plan 03 shader hooks in comments)
- Updated project.godot to set config/run/main_scene="res://scenes/world/World.tscn"

## Task Commits

Each task was committed atomically:

1. **Task 1: Copy Brotato placeholder sprites and create TileSet resource** - `331097f` (feat)
2. **Task 2: Create World scene with Y-sort hierarchy and entity scenes** - `ce1199c` (feat)

## Files Created/Modified

- `diablo-client/scenes/world/World.tscn` - Root scene with TileMapLayer hierarchy + entity container
- `diablo-client/scenes/entities/player/Player.tscn` - Player CharacterBody2D, Sprite2D, Camera2D
- `diablo-client/scenes/entities/player/Player.gd` - Player script with take_damage() stub
- `diablo-client/scenes/entities/enemy/Enemy.tscn` - Enemy CharacterBody2D, Sprite2D
- `diablo-client/scenes/entities/enemy/Enemy.gd` - Enemy script with take_damage() stub
- `diablo-client/assets/tiles/tileset.tres` - TileSet resource, ISOMETRIC shape, 128x64 tiles
- `diablo-client/assets/sprites/player/potato.png` - Brotato player sprite (copied from F:/Brotato)
- `diablo-client/assets/sprites/enemies/enemy_placeholder.png` - Brotato baby_alien sprite
- `diablo-client/project.godot` - Added config/run/main_scene pointing to World.tscn

## Decisions Made

- Used baby_alien.png as enemy placeholder — first enemy alphabetically in Brotato's enemies/ directory, clear character sprite shape
- TileSet uses null texture (no atlas PNG) — the tile_shape=ISOMETRIC and tile_size parameters are what matter for Y-sort math; Godot editor paints tiles at runtime
- Camera zoom set to 2.0 matching Brotato close-up perspective as specified in CONTEXT.md

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

Visual verification: Open Godot editor and run the scene (F5). Verify:
- Isometric tile map renders (may be empty until tiles are painted in editor)
- Player (potato sprite) and Enemy (baby_alien sprite) visible on screen
- Camera follows Player
- Sprites depth-sort correctly when positioned at different Y values

## Next Phase Readiness

- World.tscn set as main scene — F5 launches immediately
- Player.tscn and Enemy.tscn ready to receive shader materials in Plan 03
- take_damage() stubs in place with labeled Plan 03 hooks
- Brotato sprites available for visual shader testing

## Self-Check: PASSED

All critical files verified present on disk:
- diablo-client/scenes/world/World.tscn - FOUND
- diablo-client/scenes/entities/player/Player.tscn - FOUND
- diablo-client/scenes/entities/player/Player.gd - FOUND
- diablo-client/scenes/entities/enemy/Enemy.tscn - FOUND
- diablo-client/scenes/entities/enemy/Enemy.gd - FOUND
- diablo-client/assets/tiles/tileset.tres - FOUND
- diablo-client/assets/sprites/player/potato.png - FOUND
- diablo-client/assets/sprites/enemies/enemy_placeholder.png - FOUND

Commits verified: `331097f` (Task 1), `ce1199c` (Task 2)

---
*Phase: 01-foundation-rendering*
*Completed: 2026-03-16*
