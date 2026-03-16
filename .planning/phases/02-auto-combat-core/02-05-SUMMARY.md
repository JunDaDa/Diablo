---
phase: 02-auto-combat-core
plan: 05
subsystem: combat
tags: [gdscript, gut, melee-weapon, hitbox, tdd, weapons]

# Dependency graph
requires:
  - phase: 02-auto-combat-core
    plan: 01
    provides: Hitbox.gd Area2D with enable()/disable() set_deferred pattern, Events.gd skill_cast signal
  - phase: 02-auto-combat-core
    plan: 02
    provides: Events.gd skill_cast signal (enemy_died added in 02-02)
  - phase: 02-auto-combat-core
    plan: 04
    provides: Player.current_target: Node2D for MeleeWeapon attack condition check

provides:
  - MeleeWeapon.gd Node2D with cooldown float countdown driving auto-attack cycle
  - MeleeWeapon.tscn with Hitbox Area2D child (collision_mask=2) disabled by default
  - _attack() enables Hitbox for attack_duration seconds then disables — brief swing window
  - hitbox.source set to _owner_entity on each attack for damage attribution
  - test_weapon_hitbox.gd 3 real passing timing tests replacing pending stubs

affects:
  - 02-07 (MeleeWeapon will be instantiated as Player child in World scene wiring)
  - 02-06 (RangedWeapon follows same pattern with projectile direction calculation)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Dual-float countdown pattern: _cooldown_remaining and _active_remaining in _physics_process — cooldown gates attack trigger, active controls hitbox window"
    - "set_deferred enable/disable on Hitbox — prevents physics callback errors when toggling during _physics_process"
    - "MeleeWeapon uses _owner_entity.get('current_target') — safe dynamic property access, returns null if property absent"

key-files:
  created:
    - diablo-client/scenes/weapons/MeleeWeapon.gd
    - diablo-client/scenes/weapons/MeleeWeapon.tscn
  modified:
    - diablo-client/tests/unit/test_weapon_hitbox.gd

key-decisions:
  - "MeleeWeapon uses _owner_entity.get('current_target') not direct property access — safe for partial wiring before Player is fully assigned"
  - "test_weapon_hitbox.gd tests pure float arithmetic only — Area2D enable/disable requires physics scene and cannot run headless without full node tree"
  - "Hitbox child inherits Hitbox.gd from 02-01 directly — no subclassing needed; damage and source set per-attack in _attack()"

patterns-established:
  - "Weapon auto-attack pattern: physics countdown floats gate both attack triggers and hitbox windows — same pattern will be used for RangedWeapon in 02-06"
  - "Weapon-owner wiring: _owner_entity set by parent after add_child(); get() used for safe property reads until wiring completes"

requirements-completed: [CMBT-03]

# Metrics
duration: ~4min
completed: 2026-03-16
---

# Phase 2 Plan 5: MeleeWeapon Scene and Hitbox Tests Summary

**MeleeWeapon.tscn built with disabled-by-default Hitbox child; float countdown in _physics_process drives the auto-attack cycle; 3 melee timing tests replace pending stubs in test_weapon_hitbox.gd**

## Performance

- **Duration:** ~4 min
- **Started:** 2026-03-16T00:38:00Z
- **Completed:** 2026-03-16T00:42:41Z
- **Tasks:** 2 (TDD: both tasks)
- **Files created/modified:** 3

## Accomplishments
- MeleeWeapon.gd created: dual float countdown (`_cooldown_remaining`, `_active_remaining`) in `_physics_process` drives the attack cycle
- `_attack()` enables Hitbox, sets active window timer; `disable()` called when window expires
- MeleeWeapon.tscn: root Node2D + Hitbox Area2D (collision_mask=2) + CollisionShape2D CapsuleShape2D (radius=15, height=40, disabled=true)
- `_owner_entity.get("current_target")` used for safe dynamic property access — null-safe before wiring complete
- test_weapon_hitbox.gd: 3 real passing tests covering cooldown decrement, attack trigger condition, active window expiry + 1 pending ranged stub

## Task Commits

Each task committed atomically:

1. **Task 1: create MeleeWeapon.gd and MeleeWeapon.tscn** - `c81827c` (feat)
2. **Task 2: replace pending stubs with real melee timing tests** - `45b9adb` (test)

## Files Created/Modified
- `diablo-client/scenes/weapons/MeleeWeapon.gd` - MeleeWeapon Node2D with cooldown countdown, _attack(), owner entity integration
- `diablo-client/scenes/weapons/MeleeWeapon.tscn` - Scene with Hitbox Area2D child, CapsuleShape2D disabled by default
- `diablo-client/tests/unit/test_weapon_hitbox.gd` - 3 real melee timing tests + 1 pending ranged stub

## Decisions Made
- `_owner_entity.get("current_target")` rather than direct property: the `get()` method returns null if the property doesn't exist, making it safe during partial wiring before Player.gd is fully assigned.
- Tests focus on pure float arithmetic only: Area2D physics operations (enable/disable) require a full scene tree and cannot be tested headless. The timing logic is the critical correctness concern.
- Hitbox.gd reused without subclassing: damage and source are set per-attack in `_attack()`, so no weapon-specific subclass is needed.

## Deviations from Plan

None - plan executed exactly as written.

## Self-Check: PASSED
- `F:/Diablo/diablo-client/scenes/weapons/MeleeWeapon.gd` - EXISTS
- `F:/Diablo/diablo-client/scenes/weapons/MeleeWeapon.tscn` - EXISTS
- `F:/Diablo/diablo-client/tests/unit/test_weapon_hitbox.gd` - EXISTS (modified)
- commit c81827c - EXISTS (feat(02-05): create MeleeWeapon.gd and MeleeWeapon.tscn)
- commit 45b9adb - EXISTS (test(02-05): replace pending stubs with real melee timing tests)

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*
