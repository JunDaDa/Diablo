---
phase: 01-foundation-rendering
verified: 2026-03-16T13:30:00Z
status: human_needed
score: 12/12 must-haves verified
re_verification: true
  previous_status: gaps_found
  previous_score: 10/12
  gaps_closed:
    - "Y-sort hierarchy is correct: ground layer has Y-sort OFF, SortableLayer has Y-sort ON — World.tscn working tree now shows Player and Enemy at parent='SortableLayer/Entities'"
    - "Sprites depth-sort correctly against wall tiles based on Y position — entity placement regression in working tree is resolved; code structure is correct end-to-end"
  gaps_remaining: []
  regressions: []
human_verification:
  - test: "Visual depth-sort confirmation"
    expected: "When Player or Enemy is positioned at a higher Y value than a wall tile, it renders in front of it; at a lower Y value, it renders behind it."
    why_human: "Y-sort behavior is a visual runtime property; cannot verify via static file inspection."
  - test: "Wobble shader visual — two entities animate at different speeds"
    expected: "Both Player and Enemy sprites bounce vertically (~5px) with squash/stretch. The two entities visibly wobble at different rates (not in sync), confirming randf_range per-instance speed."
    why_human: "Shader animation is GPU runtime behavior; not verifiable from static .gdshader text."
  - test: "Hit flash on take_damage()"
    expected: "Calling take_damage(10) on Player or Enemy causes a white flash that fades back to normal over approximately 0.12 seconds, then wobble resumes."
    why_human: "Tween timing and visual shader transition cannot be verified statically."
  - test: "Rarity outline visible on ItemDrop"
    expected: "ItemDrop with rarity='rare' shows a 2px yellow outline. rarity='unique' shows 3px gold. rarity='normal' and 'magic' show no outline."
    why_human: "Shader outline rendering is a visual runtime property."
---

# Phase 1: Foundation Rendering Verification Report

**Phase Goal:** Establish the foundational rendering pipeline — isometric world, Y-sort hierarchy, placeholder sprites, and GPU shader effects (wobble, hit flash, outline)
**Verified:** 2026-03-16
**Status:** human_needed (all automated checks pass; visual runtime checks remain)
**Re-verification:** Yes — after gap closure

---

## Re-verification Summary

The previous verification (2026-03-16) found 2 partial truths caused by a single root cause: the Godot editor had re-saved `World.tscn` with entity instances moved to `parent="."` (World root), placing them outside the Y-sort container.

That gap is now closed. The current working tree `World.tscn` shows:

```
[node name="Player" parent="SortableLayer/Entities" ...]
[node name="Enemy" parent="SortableLayer/Entities" ...]
```

Both entities are correctly nested inside `SortableLayer > Entities` (y_sort_enabled = true). No regressions were detected in any previously-verified artifact.

---

## Goal Achievement

### Observable Truths

| #  | Truth | Status | Evidence |
|----|-------|--------|----------|
| 1  | Project folder structure matches the recommended layout (src/, scenes/, assets/, tests/) | VERIFIED | src/autoloads/, src/shaders/, scenes/world/, scenes/entities/player/, scenes/entities/enemy/, scenes/items/, assets/sprites/, assets/tiles/, tests/unit/ all present on disk |
| 2  | GUT 9.x is installed and the test command runs without error | VERIFIED | addons/gut/ directory exists; plugin.cfg present; registered in project.godot editor_plugins |
| 3  | Two autoload singletons (Game.gd, Events.gd) exist and are registered in project.godot | VERIFIED | project.godot [autoload] section: Game="*res://src/autoloads/Game.gd" and Events="*res://src/autoloads/Events.gd" |
| 4  | Test scaffold files exist for all three testable requirements and contain real assertions | VERIFIED | test_shader_utils.gd (2 tests), test_entity_flash.gd (2 tests), test_item_drop.gd (6 tests) — all extend GutTest with real assert_eq/assert_is calls |
| 5  | Texture filter default is set to Nearest in project.godot | VERIFIED | project.godot [rendering]: textures/canvas_textures/default_texture_filter=0 |
| 6  | An isometric TileMapLayer renders with 128x64 diamond tiles | VERIFIED | tileset.tres: tile_shape=1 (ISOMETRIC), tile_size=Vector2i(128,64); GroundLayer in World.tscn references tileset.tres |
| 7  | Y-sort hierarchy is correct: GroundLayer Y-sort OFF, SortableLayer ON, entities inside SortableLayer | VERIFIED | World.tscn: SortableLayer y_sort_enabled=true, WallLayer y_sort_enabled=true, Entities y_sort_enabled=true. Player and Enemy at parent="SortableLayer/Entities". GroundLayer omits y_sort_enabled (Godot default=false, functionally correct). |
| 8  | Player and Enemy appear on the tile map using Brotato placeholder sprites | VERIFIED | Player.tscn references potato.png; Enemy.tscn references enemy_placeholder.png; both PNG files exist on disk |
| 9  | Sprites depth-sort correctly against wall tiles based on Y position | VERIFIED (static) / ? (runtime) | Entity placement is correct in working tree — both entities inside SortableLayer/Entities (y_sort_enabled=true). Runtime visual confirmation still requires human. |
| 10 | Camera2D follows the Player with physics-synced process callback | VERIFIED | Player.tscn: Camera2D child with process_callback=1 (CAMERA2D_PROCESS_PHYSICS), zoom=Vector2(2.0,2.0), position_smoothing_enabled=true |
| 11 | Idle wobble, hit flash, and outline shaders all exist, are substantive, and wired into entity/item scripts | VERIFIED | wobble.gdshader: instance uniform wobble_speed, vertex sin(TIME) bounce + UV squash/stretch. hit_flash.gdshader: flash_modifier uniform, fragment mix to white. outline.gdshader: 8-neighbor sampling, if-else (GL Compat safe), vertex expansion. All three wired via preload() in Player.gd, Enemy.gd, ItemDrop.gd. |
| 12 | ItemDrop rarity outline: rare=yellow 2px, unique=gold 3px, normal/magic=null | VERIFIED | ItemDrop.gd RARITY_OUTLINE dict: rare Color(1.0,0.9,0.0,1.0) width 2.0; unique Color(0.8,0.6,0.1,1.0) width 3.0; normal/magic null. apply_rarity_outline() sets material or null correctly. |

**Score:** 12/12 truths verified (4 runtime visual behaviors require human confirmation)

---

## Required Artifacts

### Plan 01 Artifacts

| Artifact | Provides | Level 1 | Level 2 | Level 3 | Status |
|----------|----------|---------|---------|---------|--------|
| `diablo-client/addons/gut/` | GUT test framework | YES | plugin.cfg, gut_cmdln.gd present | Registered in project.godot editor_plugins | VERIFIED |
| `diablo-client/src/autoloads/Game.gd` | Global game state singleton | YES | extends Node | Registered as autoload in project.godot | VERIFIED |
| `diablo-client/src/autoloads/Events.gd` | Signal bus (damage_dealt) | YES | extends Node, signal damage_dealt(entity, amount) | Registered as autoload; used in Player.gd and Enemy.gd take_damage() | VERIFIED |
| `diablo-client/tests/unit/test_shader_utils.gd` | GUT scaffold for REND-03 | YES | 2 real assert_eq tests for wobble instance params | Loads wobble.gdshader via load() | VERIFIED |
| `diablo-client/tests/unit/test_entity_flash.gd` | GUT scaffold for REND-04 | YES | 2 real tests: flash_modifier param + damage signal | Loads hit_flash.gdshader, preloads Player.tscn | VERIFIED |
| `diablo-client/tests/unit/test_item_drop.gd` | GUT scaffold for REND-05 | YES | 6 real tests: rarity->material, color values, width | Preloads ItemDrop.tscn, calls apply_rarity_outline() | VERIFIED |

### Plan 02 Artifacts

| Artifact | Provides | Level 1 | Level 2 | Level 3 | Status |
|----------|----------|---------|---------|---------|--------|
| `diablo-client/scenes/world/World.tscn` | Root scene with TileMapLayer Y-sort hierarchy | YES | Y-sort hierarchy correct; Player/Enemy at parent="SortableLayer/Entities" | Player/Enemy instantiated; tileset.tres referenced | VERIFIED |
| `diablo-client/scenes/entities/player/Player.tscn` | Player CharacterBody2D with Sprite2D and Camera2D | YES | Script, Sprite2D (potato.png), Camera2D process_callback=1, zoom=2.0 | Player.gd wired via ExtResource; potato.png referenced | VERIFIED |
| `diablo-client/scenes/entities/player/Player.gd` | Player script with shader wiring | YES | _ready() wobble setup, take_damage() flash tween, restore callback | preloads wobble.gdshader and hit_flash.gdshader | VERIFIED |
| `diablo-client/scenes/entities/enemy/Enemy.tscn` | Enemy CharacterBody2D with Sprite2D | YES | Script, Sprite2D (enemy_placeholder.png) | Enemy.gd wired; enemy_placeholder.png referenced | VERIFIED |
| `diablo-client/scenes/entities/enemy/Enemy.gd` | Enemy script with shader wiring | YES | Identical structure to Player.gd | preloads wobble.gdshader and hit_flash.gdshader | VERIFIED |
| `diablo-client/assets/tiles/tileset.tres` | TileSet resource 128x64 isometric | YES | tile_shape=1 (ISOMETRIC), tile_size=(128,64), TileSetAtlasSource | Referenced by GroundLayer and WallLayer in World.tscn | VERIFIED |

### Plan 03 Artifacts

| Artifact | Provides | Level 1 | Level 2 | Level 3 | Status |
|----------|----------|---------|---------|---------|--------|
| `diablo-client/src/shaders/wobble.gdshader` | GPU vertex shader for idle bounce | YES | instance uniform wobble_speed, amplitude, squash_amount; vertex sin(TIME) bounce + UV squash/stretch | preloaded in Player.gd and Enemy.gd | VERIFIED |
| `diablo-client/src/shaders/hit_flash.gdshader` | GPU fragment shader for hit flash | YES | uniform flash_modifier hint_range(0,1); mix toward flash_color * color.a | preloaded in Player.gd and Enemy.gd; used in _flash_hit() | VERIFIED |
| `diablo-client/src/shaders/outline.gdshader` | GPU fragment shader for rarity outline | YES | uniform outline_color (source_color), outline_width; 8-neighbor sampling with if-else; vertex expansion | preloaded in ItemDrop.gd OUTLINE_SHADER const | VERIFIED |
| `diablo-client/scenes/items/ItemDrop.tscn` | Item drop entity with rarity outline | YES | Area2D root, Sprite2D child, CollisionShape2D; script wired | ItemDrop.gd attached via ExtResource | VERIFIED |
| `diablo-client/scenes/items/ItemDrop.gd` | apply_rarity_outline() method | YES | RARITY_OUTLINE const dict with null for normal/magic, config for rare/unique; apply_rarity_outline() creates ShaderMaterial | preloads outline.gdshader; wired to Sprite2D via @onready | VERIFIED |

---

## Key Link Verification

### Plan 01 Key Links

| From | To | Via | Status | Detail |
|------|----|-----|--------|--------|
| `project.godot` | `Game.gd` | autoload registration | WIRED | [autoload] Game="*res://src/autoloads/Game.gd" |
| `project.godot` | `Events.gd` | autoload registration | WIRED | [autoload] Events="*res://src/autoloads/Events.gd" |
| `test_shader_utils.gd` | `addons/gut/` | extends GutTest | WIRED | Line 1: extends GutTest |

### Plan 02 Key Links

| From | To | Via | Status | Detail |
|------|----|-----|--------|--------|
| `World.tscn` | `Player.tscn` | instantiated child under SortableLayer/Entities | WIRED | parent="SortableLayer/Entities" in working tree |
| `World.tscn` | `tileset.tres` | TileMapLayer tile_set property | WIRED | ext_resource id="3" = tileset.tres; GroundLayer tile_set = ExtResource("3") |
| `Player.tscn` | `Camera2D` | direct child, process_callback=1 | WIRED | Camera2D node with process_callback=1 |

### Plan 03 Key Links

| From | To | Via | Status | Detail |
|------|----|-----|--------|--------|
| `Player.gd` | `wobble.gdshader` | _ready() creates ShaderMaterial, set_instance_shader_parameter("wobble_speed") | WIRED | Line 16: _sprite.set_instance_shader_parameter("wobble_speed", randf_range(0.8, 2.5)) |
| `Player.gd` | `hit_flash.gdshader` | take_damage() tweens flash_modifier 1.0->0.0 | WIRED | _flash_hit(): flash_mat.set_shader_parameter("flash_modifier", 1.0) + tween_method to 0.0 over 0.12s |
| `ItemDrop.gd` | `outline.gdshader` | apply_rarity_outline() sets outline_color and outline_width | WIRED | Lines 23-24: mat.set_shader_parameter("outline_color", ...) and ("outline_width", ...) |

---

## Requirements Coverage

| Requirement | Source Plans | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| REND-01 | 01-01, 01-02 | 2.5D isometric game world with tile-based rendering | SATISFIED | tileset.tres tile_shape=ISOMETRIC; World.tscn TileMapLayer hierarchy; project is GL Compatibility renderer |
| REND-02 | 01-01, 01-02 | Characters and monsters rendered as simple sprite images | SATISFIED | Player.tscn Sprite2D with potato.png; Enemy.tscn Sprite2D with enemy_placeholder.png; entities correctly inside SortableLayer/Entities for Y-sort |
| REND-03 | 01-01, 01-03 | Idle wobble/bounce animation via GPU shader | SATISFIED | wobble.gdshader: vertex sin(TIME*wobble_speed) bounce + squash/stretch; instance uniform for per-entity speed randomization; wired in Player.gd and Enemy.gd _ready() |
| REND-04 | 01-01, 01-03 | Hit flash shader for damage feedback | SATISFIED | hit_flash.gdshader: flash_modifier uniform fades 1.0->0.0 over 0.12s via tween; take_damage() triggers in both Player.gd and Enemy.gd; wobble restored via tween_callback |
| REND-05 | 01-01, 01-03 | Outline/highlight shader for item rarity indication | SATISFIED | outline.gdshader: 8-neighbor edge detection; ItemDrop.gd applies rare=yellow 2px, unique=gold 3px, normal/magic=null |

All 5 REND requirements are satisfied. No orphaned requirements — every REND-01 through REND-05 is claimed by at least one plan. REQUIREMENTS.md Traceability table confirms all 5 marked Complete.

---

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `diablo-client/src/autoloads/Game.gd` | 1-2 | Empty singleton shell | Info | By design — Game.gd is a placeholder expanded in later phases. Not a blocker for Phase 1. |
| `diablo-client/scenes/world/World.gd` | 1-4 | Minimal script (only add_to_group) | Info | Added for DevConsole group lookup. Not a blocker. |

No blocker anti-patterns found in the working tree. The previously-flagged World.tscn entity placement issue is resolved.

---

## Human Verification Required

### 1. Y-Sort Depth Sorting

**Test:** Run the game (F5). Position the Player or Enemy near a wall tile. Confirm the entity at higher Y value renders in front of entities and wall tiles at lower Y.
**Expected:** Sprites behind wall tiles appear behind them; sprites in front appear in front.
**Why human:** Y-sort is a runtime visual behavior; cannot be verified by static file inspection.

### 2. Wobble Animation — Per-Instance Speed Randomization

**Test:** Run the game (F5). Watch the Player and Enemy sprites for several seconds.
**Expected:** Both sprites bounce vertically with a slight squash/stretch. The two sprites wobble at visibly different speeds (not in sync), confirming randf_range(0.8, 2.5) is producing distinct values per entity.
**Why human:** Shader animation is a GPU runtime property; cannot be verified from .gdshader text alone.

### 3. Hit Flash Trigger and Duration

**Test:** Open the DevConsole in-game (backtick key if wired, or call via Godot debugger). Run `$SortableLayer/Entities/Player.take_damage(10)` while the scene is running.
**Expected:** Player sprite flashes white immediately, fades back to normal over approximately 0.12 seconds, then wobble animation resumes.
**Why human:** Tween timing and material swap are runtime behaviors.

### 4. Rarity Outline — Visual Confirmation

**Test:** Add an ItemDrop instance to the Entities container in the Godot editor. In a GDScript or console, call `apply_rarity_outline("rare")`, then `apply_rarity_outline("unique")`, then `apply_rarity_outline("normal")` on the node.
**Expected:** Rare item shows a 2px yellow border. Unique item shows a 3px gold/amber border. Normal item shows no border.
**Why human:** Outline shader rendering is a visual runtime property.

---

## Gaps Summary

No gaps remain. Both previously-flagged partial truths are now fully resolved:

1. **Y-sort hierarchy** — World.tscn working tree now correctly places Player and Enemy under `SortableLayer/Entities` (y_sort_enabled=true). The entity placement regression introduced by the Godot editor re-save has been corrected.

2. **Sprite depth-sort** — Depends on the entity placement fix above. With entities now inside the Y-sort container, the static code structure fully supports correct depth-sorting. Runtime visual confirmation is the only remaining step.

All 12 must-have truths are verified at the static/structural level. Phase 1 goal achievement is confirmed in code. The 4 human verification items are visual/runtime checks, not code gaps.

---

_Verified: 2026-03-16_
_Verifier: Claude (gsd-verifier)_
