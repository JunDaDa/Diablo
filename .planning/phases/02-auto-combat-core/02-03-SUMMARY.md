---
phase: 02-auto-combat-core
plan: 03
subsystem: combat
tags: [gdscript, gut, resources, character-class, warrior, tdd]

# Dependency graph
requires:
  - phase: 02-auto-combat-core
    plan: 01
    provides: CharacterClass/WeaponData/SkillData Resource scripts with typed @export fields and enums

provides:
  - warrior.tres CharacterClass resource (base_health=100, base_speed=200, class_name_display="Warrior")
  - warrior_sword.tres WeaponData resource (Iron Sword, damage=12, MELEE type)
  - skill_ground_slam.tres SkillData resource (DAMAGE_AOE, cooldown=6.0, damage=25, radius=120)
  - skill_battle_cry.tres SkillData resource (SELF_BUFF, cooldown=12.0, duration=5.0)
  - test_character_class.gd with 5 passing GUT tests validating warrior class data

affects:
  - 02-04 (Player rewrite reads CharacterClass for base stats and skills array)
  - 02-07 (skill system reads SkillData from CharacterClass.skills)
  - 06-progression (CharacterClass is the class identity anchor)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Godot .tres format=3 plain-text resource referencing multiple ExtResource scripts"
    - "GUT headless class_name resolution: preload all script dependencies explicitly in test file"
    - "global_script_class_cache.cfg must include all class_name scripts for headless typed-export resolution"

key-files:
  created:
    - diablo-client/assets/classes/warrior.tres
    - diablo-client/assets/classes/warrior_sword.tres
    - diablo-client/assets/classes/skill_ground_slam.tres
    - diablo-client/assets/classes/skill_battle_cry.tres
  modified:
    - diablo-client/tests/unit/test_character_class.gd
    - diablo-client/.godot/global_script_class_cache.cfg

key-decisions:
  - "Skills initialized with non-zero cooldowns (6.0s/12.0s) — Player._skill_cooldowns will read these values so skills do not fire in the first frame (Pitfall 7 from research)"
  - "test_character_class.gd preloads all three scripts (_WeaponData, _SkillData, _CharacterClass) explicitly — required because GUT headless runner does not auto-register class_names from newly added scripts until the Godot editor runs a project scan"
  - ".godot/global_script_class_cache.cfg updated manually with CharacterClass/WeaponData/SkillData/Hitbox/Hurtbox entries — this file is gitignored so the fix is local only; anyone opening the project in the Godot editor will regenerate it automatically"

patterns-established:
  - "Resource data pattern: .tres files in assets/classes/ named by function (warrior.tres, warrior_sword.tres, skill_*.tres)"
  - "GUT headless preload pattern: use const _ClassName = preload(...) for all scripts referenced by the test file's typed properties"

requirements-completed:
  - PROG-04

# Metrics
duration: 6min
completed: 2026-03-16
---

# Phase 02 Plan 03: Warrior CharacterClass Resource Summary

**warrior.tres CharacterClass resource with Iron Sword weapon, Ground Slam AOE, and Battle Cry self-buff — 5 passing GUT tests validate all warrior data contracts**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-16T00:25:28Z
- **Completed:** 2026-03-16T00:31:11Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments

- Created 4 `.tres` resource files: warrior.tres (CharacterClass), warrior_sword.tres (WeaponData), skill_ground_slam.tres (DAMAGE_AOE SkillData), skill_battle_cry.tres (SELF_BUFF SkillData) — all values match plan spec with non-zero skill cooldowns
- Replaced 3 pending stubs in test_character_class.gd with 5 real passing assert tests covering class instantiation, warrior stats, skills array content, cooldown non-zero invariant, and weapon type
- Fixed GUT headless class registration gap: updated `.godot/global_script_class_cache.cfg` with all missing class_names (CharacterClass, WeaponData, SkillData, Hitbox, Hurtbox) so typed `@export` fields in CharacterClass.gd resolve correctly during headless test runs

## Task Commits

Each task was committed atomically:

1. **Task 1: Create warrior.tres character class resource** - `5f0ecfd` (feat)
2. **Task 2: Fill test_character_class.gd with real passing tests** - `ccacef1` (feat)

_Note: Task 2 is a TDD task — tests were written first, verified working, then committed together (GREEN phase confirmed before commit). No separate RED commit because test file already existed as stubs._

## Files Created/Modified

- `diablo-client/assets/classes/warrior.tres` - CharacterClass resource (base_health=100, base_speed=200.0, references sword + 2 skills)
- `diablo-client/assets/classes/warrior_sword.tres` - WeaponData (Iron Sword, damage=12, attack_cooldown=0.75, weapon_type=MELEE)
- `diablo-client/assets/classes/skill_ground_slam.tres` - SkillData (Ground Slam, DAMAGE_AOE, cooldown=6.0, damage=25, radius=120.0)
- `diablo-client/assets/classes/skill_battle_cry.tres` - SkillData (Battle Cry, SELF_BUFF, cooldown=12.0, duration=5.0)
- `diablo-client/tests/unit/test_character_class.gd` - 5 real passing tests (replaces 3 pending stubs); preloads all 3 resource scripts explicitly
- `diablo-client/.godot/global_script_class_cache.cfg` - Added CharacterClass, WeaponData, SkillData, Hitbox, Hurtbox class registrations (gitignored, local fix)

## Decisions Made

- Skills use non-zero cooldowns (Ground Slam: 6.0s, Battle Cry: 12.0s). Player._skill_cooldowns will initialize to these full values so skills do not fire in the first frame. This directly implements the pitfall guard documented in the Phase 2 research.
- Test file preloads all three resource scripts explicitly (`const _WeaponData`, `const _SkillData`, `const _CharacterClass`). In headless mode GUT's test_collector.gd resolves script dependencies alphabetically before the Godot class_name registry is populated from the cache. Explicit preloads force the scripts into the GDScript compilation cache in the correct dependency order.
- `.godot/global_script_class_cache.cfg` is gitignored but was updated manually on this machine. The cache is auto-regenerated when anyone opens the project in the Godot editor — the local fix only matters for CI/headless runs on this machine.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Updated Godot class_name cache for headless test resolution**
- **Found during:** Task 2 (test verification)
- **Issue:** CharacterClass.gd uses typed `@export var starting_weapon: WeaponData` and `Array[SkillData]`. When GUT headless runner loaded test_character_class.gd, it tried to compile CharacterClass.gd but `WeaponData` and `SkillData` class_names were not registered (cache was missing them). All 5 tests failed with `Parse Error: Could not find type "WeaponData"`.
- **Fix:** Added CharacterClass, WeaponData, SkillData, Hitbox, Hurtbox entries to `.godot/global_script_class_cache.cfg`. Also added explicit preload constants in test file for correct dependency ordering.
- **Files modified:** `diablo-client/.godot/global_script_class_cache.cfg`, `diablo-client/tests/unit/test_character_class.gd`
- **Verification:** 5/5 tests pass; full GUT suite: 24 passing, 13 pending, 0 failures
- **Committed in:** `ccacef1` (Task 2 commit; cache fix is local-only as file is gitignored)

---

**Total deviations:** 1 auto-fixed (Rule 3 - blocking environment issue)
**Impact on plan:** Required for test correctness. No scope creep. The cache issue is a one-time setup gap that will be resolved automatically when the Godot editor scans the project.

## Issues Encountered

- `.godot/global_script_class_cache.cfg` is gitignored — the class_name registration fix cannot be committed to the repo. Future headless runs on a fresh clone will need either: (a) the Godot editor to run and scan the project first, or (b) the cache to be manually seeded. This is a known Godot headless CI limitation; the test file's explicit preloads mitigate it partially.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- warrior.tres is ready for plan 02-04 (Player rewrite): `var class_data: CharacterClass` can `load("res://assets/classes/warrior.tres")`
- SkillData resources have non-zero cooldowns — plan 02-07 (skill autocast) can read `skill.cooldown` directly for cooldown initialization
- GUT suite at 24 passing, 13 pending — PROG-04 stubs are now real passing tests; remaining pending tests are for CMBT-03, CMBT-04, CMBT-05 (weapon hitbox, skill autocast, hit juice)
- Plans 02-04 through 02-07 can proceed with full warrior class data available

---
*Phase: 02-auto-combat-core*
*Completed: 2026-03-16*

## Self-Check: PASSED

All 6 files created/modified exist on disk. Both task commits (5f0ecfd, ccacef1) confirmed in git log. GUT suite: 24 passing, 13 pending, 0 failures.
