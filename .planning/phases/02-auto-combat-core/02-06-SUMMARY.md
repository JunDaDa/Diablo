---
phase: 02-auto-combat-core
plan: "06"
subsystem: combat
tags: [gdscript, ranged-weapon, projectile, hitbox, gut, tdd, godot]

# Dependency graph
requires:
  - phase: 02-auto-combat-core plan 02-01
    provides: Hitbox.gd class (Area2D with enable/disable, damage dispatch via Hurtbox overlap)
  - phase: 02-auto-combat-core plan 02-02
    provides: World.tscn SortableLayer/Entities container, Events.gd signals

provides:
  - RangedWeapon.gd — Node2D auto-attacks by spawning Projectile scenes toward current_target
  - Projectile.gd — CharacterBody2D moving in direction*speed, lifetime 3s or wall collision
  - Projectile.tscn — Hitbox (mask=2), LifetimeTimer, Sprite2D placeholder
  - RangedWeapon.tscn — wired with projectile_scene = Projectile.tscn
  - test_weapon_hitbox.gd — 6 passing tests (3 melee + 3 ranged direction tests)

affects:
  - Phase 02-auto-combat-core later plans that wire weapons to Player
  - Phase 03 AI agents that need to fire at player

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Projectile parenting: add_child() before global_position assignment for correct world-space transform"
    - "Scene container lookup: get_node_or_null('SortableLayer/Entities') with fallback to current_scene.add_child()"
    - "Projectile self-cleanup: lifetime Timer.timeout.connect(queue_free) + move_and_slide collision check"

key-files:
  created:
    - diablo-client/scenes/projectiles/Projectile.gd
    - diablo-client/scenes/projectiles/Projectile.tscn
    - diablo-client/scenes/weapons/RangedWeapon.gd
    - diablo-client/scenes/weapons/RangedWeapon.tscn
  modified:
    - diablo-client/tests/unit/test_weapon_hitbox.gd

key-decisions:
  - "Projectile.gd calls hitbox.enable() in _ready() — projectile hitbox is always active while in flight (unlike MeleeWeapon which toggles)"
  - "RangedWeapon uses get_node_or_null('SortableLayer/Entities') with fallback — defensive against test environments without World.tscn"
  - "Projectile direction tests are pure Vector2 math — no scene instantiation needed, fast headless execution"

patterns-established:
  - "Pattern: add_child(proj) then proj.global_position — ordering required for correct world-space transform"
  - "Pattern: Projectile lifetime via Timer.timeout.connect(queue_free) — declarative cleanup, no manual timer check"

requirements-completed:
  - CMBT-03

# Metrics
duration: 2min
completed: 2026-03-16
---

# Phase 2 Plan 06: Ranged Weapon and Projectile System Summary

**RangedWeapon fires Projectile CharacterBody2D scenes into SortableLayer/Entities via direction-normalized velocity, with Hitbox damage dispatch and 3s lifetime cleanup**

## Performance

- **Duration:** 2 min
- **Started:** 2026-03-16T00:44:24Z
- **Completed:** 2026-03-16T00:46:24Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Projectile.gd: CharacterBody2D moves at direction*speed (600.0 default), frees on 3s lifetime timer or wall collision, delegates damage via Hitbox enable in _ready()
- Projectile.tscn: wired with Hitbox (Area2D, mask=2), LifetimeTimer (one_shot, 3s), Sprite2D placeholder
- RangedWeapon.gd: fires toward current_target on cooldown (1.2s default), adds projectile to SortableLayer/Entities (not as weapon child), sets global_position after add_child()
- RangedWeapon.tscn: pre-wired with projectile_scene = Projectile.tscn
- test_weapon_hitbox.gd: replaced pending CMBT-03 stub with 3 real Vector2 direction tests; 6 total passing

## Task Commits

Each task was committed atomically:

1. **Task 1: Create Projectile.gd/.tscn and RangedWeapon.gd/.tscn** - `72c0eb6` (feat)
2. **Task 2: Fill test_weapon_hitbox.gd projectile direction tests** - `e329e75` (test)

**Plan metadata:** (docs commit follows)

## Files Created/Modified

- `diablo-client/scenes/projectiles/Projectile.gd` - CharacterBody2D projectile with direction, speed, lifetime
- `diablo-client/scenes/projectiles/Projectile.tscn` - Scene with Hitbox, LifetimeTimer, Sprite2D
- `diablo-client/scenes/weapons/RangedWeapon.gd` - Ranged auto-attacker spawning Projectile toward current_target
- `diablo-client/scenes/weapons/RangedWeapon.tscn` - Scene wired with Projectile.tscn reference
- `diablo-client/tests/unit/test_weapon_hitbox.gd` - 3 ranged direction tests added (replaced pending stub)

## Decisions Made

- Projectile calls `hitbox.enable()` in `_ready()` — projectile hitbox is always active while in flight, matching the "fire and forget" semantic (unlike MeleeWeapon which needs explicit enable/disable timing)
- Used `get_node_or_null("SortableLayer/Entities")` with fallback to `current_scene.add_child()` — defensive pattern for test environments without World.tscn loaded

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- RangedWeapon and Projectile ready to be wired to Player node (same pattern as MeleeWeapon._owner_entity)
- All 4 weapon files (MeleeWeapon + RangedWeapon) present in diablo-client/scenes/weapons/
- GUT suite: 34 passing, 7 pending — baseline maintained

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*

## Self-Check: PASSED

- FOUND: diablo-client/scenes/projectiles/Projectile.gd
- FOUND: diablo-client/scenes/projectiles/Projectile.tscn
- FOUND: diablo-client/scenes/weapons/RangedWeapon.gd
- FOUND: diablo-client/scenes/weapons/RangedWeapon.tscn
- FOUND: .planning/phases/02-auto-combat-core/02-06-SUMMARY.md
- FOUND: commit 72c0eb6 (feat: Task 1)
- FOUND: commit e329e75 (test: Task 2)
