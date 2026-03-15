---
phase: 2
slug: auto-combat-core
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-16
---

# Phase 2 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | GUT 9.6.0 (installed at `diablo-client/addons/gut/`) |
| **Config file** | `diablo-client/.gut_editor_opts.json` (auto-created by GUT) |
| **Quick run command** | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit` |
| **Full suite command** | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit -glog=2` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit`
- **After every plan wave:** Run `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit -glog=2`
- **Before `/gsd:verify-work`:** Full suite must be green + visual combat inspection
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 2-01-01 | 01 | 0 | CMBT-01 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_auto_movement.gd -gexit` | ❌ Wave 0 | ⬜ pending |
| 2-01-02 | 01 | 0 | CMBT-02 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_targeting.gd -gexit` | ❌ Wave 0 | ⬜ pending |
| 2-01-03 | 01 | 0 | CMBT-03 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_weapon_hitbox.gd -gexit` | ❌ Wave 0 | ⬜ pending |
| 2-01-04 | 01 | 0 | CMBT-04 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_skill_autocast.gd -gexit` | ❌ Wave 0 | ⬜ pending |
| 2-01-05 | 01 | 0 | CMBT-05 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_hit_juice.gd -gexit` | ❌ Wave 0 | ⬜ pending |
| 2-01-06 | 01 | 0 | PROG-04 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_character_class.gd -gexit` | ❌ Wave 0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `diablo-client/tests/unit/test_auto_movement.gd` — stubs for CMBT-01
- [ ] `diablo-client/tests/unit/test_targeting.gd` — stubs for CMBT-02
- [ ] `diablo-client/tests/unit/test_weapon_hitbox.gd` — stubs for CMBT-03
- [ ] `diablo-client/tests/unit/test_skill_autocast.gd` — stubs for CMBT-04
- [ ] `diablo-client/tests/unit/test_hit_juice.gd` — stubs for CMBT-05
- [ ] `diablo-client/tests/unit/test_character_class.gd` — stubs for PROG-04
- [ ] `diablo-client/scenes/weapons/` directory — weapon scene stubs
- [ ] `diablo-client/scenes/projectiles/` directory — projectile scene stubs
- [ ] `diablo-client/src/resources/` directory — CharacterClass.gd, SkillData.gd, WeaponData.gd stubs

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Player visually moves toward enemy on screen | CMBT-01 | Visual movement, not testable headless | Run game, observe player auto-moves to enemy |
| Melee arc sweep visually occurs | CMBT-03 | Animation/visual timing | Run game, observe sweep animation |
| Projectile visually fires toward enemy | CMBT-03 | Visual trajectory | Run game, observe projectile path |
| Screen shakes on hit | CMBT-05 | Perceptual game feel | Run game, hit enemy, observe shake |
| Freeze frame pauses on hit | CMBT-05 | Perceptual game feel | Run game, hit enemy, observe brief freeze |
| Character class visually distinct | PROG-04 | Sprite/visual identity | Run game, verify class sprite visible |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
